class My::SkillsController < ApplicationController
  before_action :require_authentication
  before_action :set_skill, only: [:show, :download, :destroy, :hard_destroy]

  def index
    @skills = Current.user.skills.order(created_at: :desc).page(params[:page]).per(20)
  end

  def new
  end

  def create
    # 支持 ZIP 文件或文件夹上传
    uploaded_file = params[:skill_zip]
    uploaded_files = params[:skill_files]

    unless uploaded_file || uploaded_files
      redirect_to new_my_skill_path, alert: '请选择文件或文件夹'
      return
    end

    # 如果是文件夹上传，需要先打包成 ZIP
    if uploaded_files
      uploaded_file = create_zip_from_files(uploaded_files)
    end

    service = SkillUploadService.new(Current.user, uploaded_file)
    @skill = service.call

    if @skill
      SkillAuditLog.log(actor: Current.user, action: 'skill.create', target: @skill)
      redirect_to my_skill_path(@skill), notice: t('hub_skills.flash.uploaded')
    else
      flash.now[:alert] = service.errors.first
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def download
    return redirect_to my_skill_path(@skill), alert: 'No version available' unless @skill.latest_version

    service = SkillDownloadService.new(
      @skill,
      user: Current.user,
      ip_address: request.remote_ip
    )

    if service.call
      redirect_to service.skill_version.zip_download_url, allow_other_host: true
    else
      redirect_to my_skill_path(@skill), alert: service.errors.first
    end
  end

  def destroy
    @skill.soft_delete!
    SkillAuditLog.log(actor: Current.user, action: 'skill.soft_delete', target: @skill)
    redirect_to my_skills_path, notice: t('hub_skills.flash.deleted')
  end

  def hard_destroy
    slug = @skill.slug
    user = @skill.user
    @skill.skill_versions.destroy_all
    @skill.destroy!
    SkillReservedSlug.reserve(slug, user) if slug.present?
    SkillAuditLog.log(actor: Current.user, action: 'skill.hard_delete', metadata: { slug: slug })
    redirect_to my_skills_path, notice: t('hub_skills.flash.deleted')
  end

  private

  def set_skill
    @skill = Current.user.skills.find(params[:id])
  end

  def create_zip_from_files(files)
    require 'zip'
    require 'tempfile'

    # 创建临时 ZIP 文件
    temp_zip = Tempfile.new(['skill', '.zip'])

    begin
      Zip::File.open(temp_zip.path, Zip::File::CREATE) do |zipfile|
        files.each do |file|
          # 获取相对路径（去掉第一层文件夹名）
          relative_path = file.original_filename.split('/')[1..-1]&.join('/') || file.original_filename

          # 添加文件到 ZIP
          zipfile.get_output_stream(relative_path) do |f|
            f.write(file.read)
          end
        end
      end

      # 返回一个类似 uploaded file 的对象
      uploaded_file = ActionDispatch::Http::UploadedFile.new(
        tempfile: temp_zip,
        filename: 'skill.zip',
        type: 'application/zip'
      )

      uploaded_file
    rescue => e
      temp_zip.close
      temp_zip.unlink
      raise e
    end
  end
end
