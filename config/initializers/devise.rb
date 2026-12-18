require "devise/orm/active_record"

Devise.setup do |config|
  config.stretches = 1 if Rails.env.test?
  config.password_length = 12..72
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end
