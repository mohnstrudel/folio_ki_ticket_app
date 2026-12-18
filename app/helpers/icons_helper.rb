module IconsHelper
  PATHS = {
    moon: "M20.7 14.6A9 9 0 0 1 9.4 3.3a9 9 0 1 0 11.3 11.3Z",
    sun: "M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M5 19l1.5-1.5m11-11L19 5"
  }.freeze

  def icon(name, label: nil)
    raise ArgumentError, "An icon label must be nonempty" if !label.nil? && label.blank?

    accessibility = label ? { role: "img", aria: { label: label } } : { aria: { hidden: true } }
    tag.svg(viewBox: "0 0 24 24", class: "icon", focusable: "false", **accessibility) do
      tag.path(d: PATHS.fetch(name.to_sym))
    end
  end
end
