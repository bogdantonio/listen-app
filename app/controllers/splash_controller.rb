class SplashController < ApplicationController
  allow_unauthenticated_access only: :splash

  def splash
    redirect_to home_path if authenticated?
  end
end
