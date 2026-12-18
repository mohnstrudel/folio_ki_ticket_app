require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  it "uses English UI text and euro amounts" do
    expect(I18n.default_locale).to eq(:en)
    expect(helper.t("application_name")).to eq("Folio")
    expect(helper.number_to_currency(1234.5)).to eq("€1,234.50")
  end

  it "stores UTC instants and uses the configured business calendar" do
    expect(ActiveRecord.default_timezone).to eq(:utc)
    expect(Time.zone.name).to eq(ENV.fetch("FOLIO_TIME_ZONE", "Europe/Berlin"))
    expect(Date.current.beginning_of_week).to be_monday
  end

  it "displays the local date across a Berlin month boundary" do
    Time.use_zone("Europe/Berlin") do
      expect(helper.business_time(Time.utc(2026, 11, 30, 23))).to eq("01 Dec 2026, 00:00 CET")
    end
  end

  it "distinguishes the repeated hour when daylight saving ends" do
    Time.use_zone("Europe/Berlin") do
      expect(helper.business_time(Time.utc(2026, 10, 25, 0, 30))).to eq("25 Oct 2026, 02:30 CEST")
      expect(helper.business_time(Time.utc(2026, 10, 25, 1, 30))).to eq("25 Oct 2026, 02:30 CET")
    end
  end
end
