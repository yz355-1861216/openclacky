class UserMailer < ApplicationMailer
  def password_reset
    @user = params[:user]
    @signed_id = @user.generate_token_for(:password_reset)

    mail to: @user.email, subject: "[#{Rails.application.config.x.appname}] #{I18n.t('emails.password_reset.subject')}"
  end

  def email_verification
    @user = params[:user]
    @signed_id = @user.generate_token_for(:email_verification)

    mail to: @user.email, subject: "[#{Rails.application.config.x.appname}] #{I18n.t('emails.email_verification.subject')}"
  end

  def invitation_instructions
    @user = params[:user]
    @signed_id = @user.generate_token_for(:password_reset)

    mail to: @user.email, subject: "[#{Rails.application.config.x.appname}] #{I18n.t('emails.invitation.subject')}"
  end
end
