require "rails_helper"

RSpec.describe "shared/_mascot", type: :view do
  it "renders a decorative mark by default" do
    render partial: "shared/mascot"
    expect(rendered).to have_css('svg.mascot[aria-hidden="true"][focusable="false"]')
  end

  it "renders distinct expressions with a supplied accessible name" do
    graphics = %i[default success alert empty].map do |expression|
      markup = view.render(partial: "shared/mascot", locals: { expression: expression, label: "Folio", size: 32 })
      expect(markup).to have_css('svg[role="img"][aria-label="Folio"][width="32"]')
      markup
    end
    expect(graphics.uniq.length).to eq(4)
  end
end
