class Admin::HubUsersController < Admin::BaseController
  def index
    @users = User.order(created_at: :desc).page(params[:page]).per(30)
    @users = @users.where(role: params[:role]) if params[:role].present?
    @users = @users.where.not(banned_at: nil) if params[:banned] == '1'
  end

  def show
    @user = User.find(params[:id])
    @skills = @user.skills.order(created_at: :desc)
    @audit_logs = SkillAuditLog.where(actor: @user).order(created_at: :desc).limit(20)
  end

  def ban
    @user = User.find(params[:id])
    @user.update!(banned_at: Time.current)
    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.user.ban',
      target: @user,
      metadata: { reason: params[:reason] }
    )
    redirect_to admin_hub_user_path(@user), notice: t('admin.hub_users.ban')
  end

  def unban
    @user = User.find(params[:id])
    @user.update!(banned_at: nil)
    SkillAuditLog.log(actor: Current.administrator, action: 'admin.user.unban', target: @user)
    redirect_to admin_hub_user_path(@user), notice: t('admin.hub_users.unban')
  end

  def change_role
    @user = User.find(params[:id])
    new_role = params[:role]

    unless User::ROLES.include?(new_role)
      redirect_to admin_hub_user_path(@user), alert: 'Invalid role'
      return
    end

    old_role = @user.role
    @user.update!(role: new_role)
    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.user.change_role',
      target: @user,
      metadata: { from_role: old_role, to_role: new_role }
    )

    redirect_to admin_hub_user_path(@user), notice: t('admin.hub_users.change_role')
  end
end
