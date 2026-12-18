# Folio visual system

The StoreMate reference screenshot was unavailable during setup. [Section 3 of the brief](Folio-Claude-Prompt.md) supplies the measurements. The shared [stylesheet](app/assets/stylesheets/application.css) defines semantic custom properties for the palette and layout.

- Align content to a centered 1370 px container with 16–32 px fluid gutters. Use an 86 px header, 20–24 px gaps, white cards with 24 px corners and warm rules on cream.
- Use the operating system's rounded face for display text and Avenir Next or the system stack for body text. The system supplies its own licensed fonts. No font files ship with Folio. Use 16 px body text, 24 px section headings and a 42 px desktop greeting.
- Use the darker royal blue for primary buttons with white text, blue underlined links and a visible focus ring. Reserve lighter blue for decoration. Keep controls at least 44 px tall and pair status colors with text.
- Light mode is the default. Dark mode replaces the semantic colors with deep violet surfaces, warm off-white text and pale blue links. A one-year browser cookie preserves the choice across staff sessions. Both modes use the same keyboard focus indicator.

## Icons

Use `icon(:moon)` alongside visible text. The helper hides decorative SVGs from assistive technology. For a standalone image, pass a translated `label:`. For an icon-only action, name its button or link with a translated `aria-label` and leave the icon decorative.

The original paths in [IconsHelper](app/helpers/icons_helper.rb) use a 24-unit view box and inherit text color. If licensed Font Awesome 7 Notdog assets become available, register the permitted local assets in this helper and follow their distribution terms.

## Staff navigation

The horizontal header collapses behind Menu at 1280 px and arranges destinations in two columns at 620 px. Escape closes the active disclosure and returns focus. Without JavaScript, the links remain visible. Use `aria-current="page"` for the active destination and disabled text for unavailable sections.

## Component showcase

In development, sign in as an administrator and choose **Administration → Component showcase**. Switch appearance to review both palettes. Open the sample dialog with the keyboard, then check that Escape and Close preview restore focus to the trigger. Reduced motion keeps the loading text and hides the animated progress bar. The examples use fictional data and the form controls have no delivery action.

## Mascot

Render the original cream-and-peach cat with `render "shared/mascot", size: 48`. Use the default face for the wordmark, greeting and footer. Reserve `expression: :success`, `:alert` and `:empty` for their corresponding states. The graphic is decorative beside equivalent text. Pass a translated `label:` when it conveys meaning on its own.
