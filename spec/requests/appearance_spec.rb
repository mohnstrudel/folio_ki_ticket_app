require "rails_helper"

RSpec.describe "Appearance preferences", type: :request do
  it "rejects invalid appearance values" do
    patch appearance_path, params: { theme: "unknown" }
    expect(response).to have_http_status(:bad_request)
  end

  it "ignores an external return URL" do
    patch appearance_path, params: { theme: "dark" }, headers: { "Referer" => "https://external.example.test/" }
    expect(response).to redirect_to(root_path)
  end
end
