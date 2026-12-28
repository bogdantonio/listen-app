class WelcomeController < ApplicationController
  allow_unauthenticated_access

  def index
    return redirect_to home_path if authenticated?

    @photo = WelcomeHelper::WELCOME_PHOTOS.sample
  end

  def about
  end

  def contact
  end
end
