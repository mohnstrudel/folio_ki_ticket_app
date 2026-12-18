require "rails_helper"

RSpec.describe IconsHelper, type: :helper do
  it "keeps decorative SVGs out of the accessibility tree" do
    html = helper.icon(:moon)
    expect(html).to have_css('svg.icon[aria-hidden="true"][focusable="false"] path[d]', visible: :all)
    expect(html).not_to include("aria-label")
  end

  it "provides an escaped accessible name for standalone images" do
    html = helper.icon(:sun, label: 'Daylight "on" <script>')
    expect(html).to have_css('svg[role="img"][aria-label]', visible: :all)
    expect(html).not_to include("<script>", "aria-hidden")
  end

  it "rejects empty names and unregistered assets" do
    expect { helper.icon(:sun, label: " ") }.to raise_error(ArgumentError)
    expect { helper.icon(:unregistered) }.to raise_error(KeyError)
  end
end
