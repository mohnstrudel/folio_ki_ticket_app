class AppearancesController < ApplicationController
  skip_before_action :authenticate_user!, only: :update

  def update
    # This browser preference is available before sign-in and reads no staff data.
    skip_policy_scope
    theme = params.expect(:theme)
    return head :bad_request unless %w[light dark].include?(theme)

    cookies[:theme] = { value: theme, expires: 1.year.from_now, httponly: true, same_site: :lax }
    redirect_back_or_to root_path, allow_other_host: false, status: :see_other
  end
end
