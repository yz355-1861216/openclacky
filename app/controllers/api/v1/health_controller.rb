class Api::V1::HealthController < Api::BaseController
  def index
    render json: {
      status: I18n.t('api.health.status'),
      message: I18n.t('api.health.message'),
      timestamp: Time.current.iso8601,
      version: '1.0.0'
    }
  end
end
