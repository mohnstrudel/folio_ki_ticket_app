require "rails_helper"

RSpec.describe "Rails health check", type: :request do
  it "responds successfully without a staff session" do
    get "/up"

    expect(response).to have_http_status(:ok)
  end
end
