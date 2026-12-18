class FolioPreview
  attr_reader :tickets, :topics, :mailboxes

  def initialize(visible_brands, now: Time.current)
    @month = now.in_time_zone.to_date.beginning_of_month
    @mailboxes = []
    @tickets = []
    @topics = []
    @activity = { @month => [], @month.prev_month => [] }

    samples = YAML.safe_load_file(Rails.root.join("preview/brands.yml"))
    visible_brands.each do |brand|
      next unless samples.key?(brand.slug)

      data = samples.fetch(brand.slug).deep_symbolize_keys
      mailbox = data.fetch(:mailbox).merge(brand: brand)
      @mailboxes << mailbox
      data.fetch(:tickets).each do |ticket|
        @tickets << ticket.merge(brand: brand, mailbox: mailbox.fetch(:address),
          updated_at: now - ticket.fetch(:age_minutes).minutes)
      end
      @topics << data.fetch(:topic).merge(brand: brand)
      data.fetch(:team).each do |person|
        @activity[@month] << person.fetch(:current).merge(brand: brand, name: person.fetch(:name))
        @activity[@month.prev_month] << person.fetch(:previous).merge(brand: brand, name: person.fetch(:name))
      end
    end
  end

  def inbox
    tickets.select { |ticket| ticket[:status] == "open" }
      .sort_by { |ticket| [ ticket[:overdue] ? 0 : 1, ticket[:updated_at] ] }
  end

  def ai_resolutions
    tickets.count do |ticket|
      ticket[:status] == "solved" && ticket[:resolved_by] == "ai" && ticket[:dispatch_confirmed]
    end
  end

  def activity(date)
    @activity.fetch(date.in_time_zone.to_date.beginning_of_month, [])
  end

  def spend_cents
    mailboxes.sum { |mailbox| mailbox.fetch(:spend_cents) }
  end

  def budget_cents
    mailboxes.sum { |mailbox| mailbox.fetch(:budget_cents) }
  end
end
