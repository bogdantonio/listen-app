class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Too many attempts. Try again in a few minutes." }

  def new
  end

  def create
    credentials = params.permit(:email_address, :password)

    if credentials[:email_address].blank?
      flash.now[:alert] = "Enter your email address."
      render :new, status: :unprocessable_content
    elsif credentials[:password].blank?
      flash.now[:alert] = "Enter your password."
      render :new, status: :unprocessable_content
    elsif user = User.authenticate_by(credentials)
      start_new_session_for user
      redirect_to after_authentication_url
    else
      flash.now[:alert] = "Email address or password is incorrect."
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
