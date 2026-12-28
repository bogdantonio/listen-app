class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: [ :edit, :update ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_password_path, alert: "Too many attempts. Try again in a few minutes." }

  def new
  end

  def create
    unless params[:email_address].to_s.strip.match?(URI::MailTo::EMAIL_REGEXP)
      @errors = { email_address: [ "Enter a valid email address" ] }
      return render :new, status: :unprocessable_content
    end

    if user = User.find_by(email_address: params[:email_address])
      PasswordsMailer.reset(user).deliver_later
      redirect_to new_session_path, notice: "Check your email for password reset instructions."
    else
      @errors = { email_address: [ "No account found with that email address" ] }
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    password_params = params.permit(:password, :password_confirmation)

    if password_params[:password].blank?
      @errors = { password: [ "Password can't be blank" ] }
      render :edit, status: :unprocessable_content
    elsif @user.update(password_params)
      @user.sessions.destroy_all
      redirect_to new_session_path, notice: "Password has been reset."
    else
      @errors = @user.errors.to_hash(true)
      render :edit, status: :unprocessable_content
    end
  end

  private
    def set_user_by_token
      @user = User.find_by_password_reset_token!(params[:token])
    rescue ActiveSupport::MessageVerifier::InvalidSignature
      redirect_to new_password_path, alert: "Password reset link is invalid or has expired."
    end
end
