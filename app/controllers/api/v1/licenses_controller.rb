class Api::V1::LicensesController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :find_license, only: [:activate, :check_version]

  # POST /api/v1/licenses/activate
  # Activates a license key on a device
  # 
  # Parameters:
  #   - license_key: string (required)
  #   - device_id: string (required)
  #   - device_info: json (optional) - device metadata
  #
  # Response:
  #   - status: success/error
  #   - message: descriptive message
  #   - data: { license, expires_at, skills, decrypt_token }
  def activate
    unless params[:license_key].present? && params[:device_id].present?
      return render json: { 
        status: 'error', 
        message: I18n.t('api.licenses.activate.missing_params') 
      }, status: :bad_request
    end

    # Check if license can be activated
    unless @license.status == 'unused' || @license.status == 'active'
      return render json: {
        status: 'error',
        message: I18n.t('api.licenses.activate.invalid_status', status: @license.status)
      }, status: :forbidden
    end

    # Check device limit
    if @license.activated_devices.where(device_id: params[:device_id]).none?
      if @license.activated_devices.count >= @license.device_limit
        return render json: {
          status: 'error',
          message: I18n.t('api.licenses.activate.device_limit_reached')
        }, status: :forbidden
      end
    end

    # Activate license or update existing device
    device = @license.activated_devices.find_or_initialize_by(device_id: params[:device_id])
    device.device_info = params[:device_info] || {}
    device.activated_at ||= Time.current
    device.last_seen_at = Time.current
    device.save!

    # Update license status
    if @license.status == 'unused'
      @license.update!(
        status: 'active',
        activated_at: Time.current,
        expires_at: Time.current + @license.license_plan.validity_days.days
      )
    else
      # Update last_seen for existing activation
      device.update!(last_seen_at: Time.current)
    end

    # Generate decrypt token (JWT or simple token)
    decrypt_token = generate_decrypt_token(@license, params[:device_id])

    # Get skills from license plan
    skills = @license.license_plan.skills.map do |skill|
      {
        id: skill.id,
        name: skill.name,
        version: skill.version,
        encrypted: skill.encrypted,
        checksum: skill.skill_versions.last&.checksum
      }
    end

    render json: {
      status: 'success',
      message: I18n.t('api.licenses.activate.success'),
      data: {
        license_key: @license.key,
        status: @license.status,
        expires_at: @license.expires_at&.iso8601,
        device_id: params[:device_id],
        device_limit: @license.device_limit,
        activated_devices: @license.activated_devices.count,
        skills: skills,
        decrypt_token: decrypt_token
      }
    }
  rescue => e
    render json: {
      status: 'error',
      message: e.message
    }, status: :internal_server_error
  end

  # POST /api/v1/licenses/check_version
  # Checks for skill updates
  # 
  # Parameters:
  #   - license_key: string (required)
  #   - device_id: string (required)
  #   - current_versions: hash (required) - { skill_id => version }
  #
  # Response:
  #   - status: success/error
  #   - updates_available: boolean
  #   - updates: array of skills with new versions
  def check_version
    unless params[:license_key].present? && params[:device_id].present?
      return render json: {
        status: 'error',
        message: I18n.t('api.licenses.check_version.missing_params')
      }, status: :bad_request
    end

    # Verify device is activated
    device = @license.activated_devices.find_by(device_id: params[:device_id])
    unless device
      return render json: {
        status: 'error',
        message: I18n.t('api.licenses.check_version.device_not_activated')
      }, status: :forbidden
    end

    # Update last_seen
    device.update!(last_seen_at: Time.current)

    # Check for updates
    current_versions = params[:current_versions] || {}
    updates = []

    @license.license_plan.skills.each do |skill|
      current_version = current_versions[skill.id.to_s]
      if current_version != skill.version
        latest_version = skill.skill_versions.order(created_at: :desc).first
        updates << {
          skill_id: skill.id,
          name: skill.name,
          current_version: current_version,
          latest_version: skill.version,
          checksum: latest_version&.checksum,
          release_notes: latest_version&.release_notes
        }
      end
    end

    render json: {
      status: 'success',
      updates_available: updates.any?,
      updates: updates,
      license_status: @license.status,
      expires_at: @license.expires_at&.iso8601
    }
  rescue => e
    render json: {
      status: 'error',
      message: e.message
    }, status: :internal_server_error
  end

  private

  def find_license
    @license = License.find_by(key: params[:license_key])
    unless @license
      render json: {
        status: 'error',
        message: I18n.t('api.licenses.invalid_license')
      }, status: :not_found
    end
  end

  def generate_decrypt_token(license, device_id)
    # Simple token generation - in production use JWT with expiration
    # Token format: license_id + device_id + timestamp + signature
    data = "#{license.id}:#{device_id}:#{Time.current.to_i}"
    signature = Digest::SHA256.hexdigest("#{data}:#{Rails.application.secret_key_base}")
    Base64.urlsafe_encode64("#{data}:#{signature}")
  end
end
