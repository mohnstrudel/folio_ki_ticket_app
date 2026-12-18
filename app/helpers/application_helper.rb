module ApplicationHelper
  def business_time(timestamp)
    l(timestamp.in_time_zone, format: :business)
  end
end
