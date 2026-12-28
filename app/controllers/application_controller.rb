class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # iMessage makes its link previews with a bot that claims to be a 2015 Safari, so let that through.
  allow_browser versions: :modern, unless: -> { request.user_agent.to_s.include?("facebookexternalhit") }

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
