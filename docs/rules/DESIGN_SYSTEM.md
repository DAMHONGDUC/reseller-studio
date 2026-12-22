# Design system

Read before building any screen or widget, or touching `packages/mobile-system-design-kit/`.

## Where things live

| What | Where |
|---|---|
| Components, sizes, motion | `package:system_design/system_design.dart`, from the submodule. Every name starts with `SD` |
| Logger, ids, crash reporter | `package:system_design_core/common.dart`: pure Dart, so `domain/` may import it |
| Colours, light and dark | `AppPalette`, read as `context.palette` |
| Text scale | `context.textTheme`, with `.semiBold`, `.tabular`, `.muted`, `.faint` |
| Screen gutter, gaps, insets | `AppPadding` |
| Corners | `AppRadius` |
| Glyphs by meaning | `AppIconConstant` |
| Widgets this app adds | `lib/core/widgets/` |
| Rules of the kit itself | `packages/mobile-system-design-kit/docs/rules/COMPONENTS.md` |

- **Material comes from `package:material_ui/material_ui.dart`**, never `package:flutter/material.dart`.
- **The kit first.** A look the kit has is never drawn again here; a gap in it is filled there, not on a screen.
- **The kit is shared.** A change lands in every app, so it is committed on the submodule's `main` and tested there.

## Code

| Rule | Detail |
|---|---|
| No `=>` for a widget | Pass the widget itself, or write a body with `return`: builders, `build`, getters |
| Check it | `packages/mobile-system-design-kit/flutter/tool/widget_bodies.sh lib test` |
| No raw number | No `16.w`, no typed colour, weight or duration: a token names it |
| Numbers live in the class | A doc names the field, never its value |

## Spacing

| Rule | Detail |
|---|---|
| One owner per gap | Never two numbers added that both mean "the space here" |
| A gap belongs to the item below it | No widget pads its own bottom to hold a sibling off |
| A shared widget has no gutter | The screen placing it does; a scroll view gives everything one gutter |
| `topGap` is a `SizedBox` the screen places | Never padding, never added to a bar's height |
| A filter strip fits its chips | `AppFilterStrip`: gap placed by the screen, above and below |
| Insets come from the view | A shell's `Scaffold` zeroes `MediaQuery`; `AppPadding.statusBarInset` and `bottom` read around it |
| A tab screen passes `floatingNav: true` | Its list scrolls under the bar and clears it at the end |

## Tab bar

- **`AppBottomNavigation` is the frame**: `SDGlassTabBar` on a phone, `SDNavPanel` on a tablet (`RESPONSIVE.md`).
- **Glyphs only.** Each tab keeps its label for the screen reader.
- **The selected tab is a lens behind the glyph, and the glyph changes colour.** The lens slides, never fades.
- **It leaves while a tab scrolls down and comes back on the way up.** The shell owns that; only the tab's main list counts, and the clearance under the last row stays.
- **A swipe across the page moves to the next tab**, on a phone only.
- **A detail screen has no bar**: its route sits on the root navigator.

## Bars

- **`AppHeader` is every screen's app bar**; no screen builds an `AppBar`.
- **`AppSearchHeader` is for a screen whose search box is the point.** The box docks into the bar as the list scrolls.
- **An action with an icon alone is `SDRoundButton`.** It tints when it holds something: a filter, an unread count.
- **A detail screen opens its actions from `more_vert`** (`AppDetailActionButton`), never a labelled button.
- **A filter strip is not part of the bar**, and stays put while the list scrolls.
- **The create button is `SDFloatingButton` in `AppAddFabScaffold`**: a `+`, no title, same place on every screen.

## Cards and rows

- **A card is `SDCard`, a heading over one is `AppSection`.** The heading sits one step in from the card's edge, for its round corner.
- **A row card is information at the start and its affordance at the end.** Something tappable without an end glyph is a bug; something inert draws none.
- **The end glyph is `AppRowChevron`**, on the title row of a tall card. Its target overhangs the padding (`AppRowIconButton`).
- **A line between rows is `SDDivider`**, between items only and edge to edge.
- **A list of physical things shows a photo, not an icon.**
- **A section never folds.**
- **A swipe is `SDSwipeRow`**: one action each way at most, never the only way to do it.

## Colour and type

- **Colour is never the only signal**: a word, a glyph or a sign says it too.
- **One loud element per screen.**
- **A hue lives in a mark, never in a slab.** Text on it is ink, not grey.
- **Depth is a hairline, never a shadow.**
- **Every price, cost and total is `.tabular`.**
- **An enum's colour and label live in one extension beside the enum** (`ItemStatusDisplay`), and every tag of that value uses them. A hue is named, never numbered.
- **A state is `SDStatusPill` or `SDTagPill`; a choice is `SDChoiceChip`.**
- **A chart hides its marks from screen readers and reads out a summary.**

## Forms

- **Money is `MoneyField`**: it groups digits as they are typed. No screen writes its own formatter.
- **A tap outside a field closes the keyboard.**
- **A required field is marked by the field** (`isRequired`), never by its label's text.
- **A placeholder is fainter than any real text.**

## Messages and sheets

- **A message is `SDNotice`**, from the top, and taps pass through it. Never `ScaffoldMessenger`.
- **An add that worked says nothing**: the new row is the confirmation.
- **A sheet is `AppSheet`**: it carries a close button and is as tall as its content, up to `SDSheet.maxHeightFactor`.
- **A sheet's one button goes in `action`**, held under the scrolling body so it is always in view.
- **A sheet's options share one card, with a line between them** (`AppSheetOptionList`); an action is a tile, a label and a target (`AppSheetActionRow`).
- **Every option that can be the chosen one is `AppSelectableRow`.**

## Buttons

- **The look is a prop**: primary is filled, secondary is outlined, danger is outlined in red.
- **"Continue with Apple" and "Continue with Google" are `AppVendorButton`**: black or white, as Apple asks, never the brand colour.

## Motion

- **Every duration is read through `SDMotion.of(context, …)`**, so Reduce Motion switches it off in one place.
- **Short and calm**: no flash, no bounce, nothing that loops except a loading ring.

A mockup is reference, not authority: where it disagrees with this file, this file wins, and the report says what was overridden.
