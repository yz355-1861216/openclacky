class Api::V1::SessionsController < Api::BaseController
  # API login endpoint specifically for curl/API usage
  def login
    if user = User.authenticate_by(email: params[:email], password: params[:password])
      @session = user.sessions.create!
      
      render json: {
        user: {
          id: user.id,
          name: user.name,
          email: user.email
        },
        session_token: @session.id,
        message: I18n.t('api.sessions.login_success')
      }, status: :ok
    else
      render json: {
        error: I18n.t('api.sessions.login_error')
      }, status: :unauthorized
    end
  end

  def destroy
    @session = Current.session
    if @session
      @session.destroy!
      render json: { message: I18n.t('api.sessions.logout_success') }, status: :ok
    else
      render json: { error: I18n.t('api.sessions.no_active_session') }, status: :unauthorized
    end
  end
end
