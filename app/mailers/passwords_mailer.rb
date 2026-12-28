class PasswordsMailer < ApplicationMailer
  def reset(user)
    @reset_url = edit_password_url(user.password_reset_token)
    @expires_in = user.password_reset_token_expires_in

    mail subject: "Reset your Listen password", to: user.email_address
  end
end
