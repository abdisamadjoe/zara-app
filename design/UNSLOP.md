# Zara: how the app should look and read

Keep to this when adding a screen, so new work does not drift back to a template.

## Direction

- **What it is.** One restaurant's own ordering app. People open it hungry and want to be done quickly.
- **Character.** Plain, quick, appetising, exact.
- **World.** A bright counter: white, leaf green, and food cut out of its background.
- **Moments.** The food photo, the running total, the order moving forward.
- **Signature.** The food itself, large and cut out, on white or pale green (`lib/core/widgets/net_image.dart`).
- **Reference.** Home, dish page and cart follow a design picked on 23 Dec 2026:
  [Food Ordering App UI by Sheikh Naeem](https://dribbble.com/shots/27737085-Food-Ordering-App-UI-Modern-Food-Delivery-Mobil).
  Where it and a rule below disagree, those three screens follow the design. Its photos and artwork are not used.
- **Green pages.** Login, sign-up, order tracking, order placed and profile carry the same idea on: pale green on top, a white
  sheet with round corners below (`lib/core/widgets/green_page.dart`). Red instead of green only when an order stopped.
- **Welcome.** One page, one picture (a boda riding over a pizza), one sentence, one button. Nothing else goes on it.
- **Money.** Checkout, orders, dashboard and reports use the docket: name on the left, figure on the right, hairlines
  between groups (`lib/core/widgets/docket.dart`).

## Rules

| | |
|---|---|
| Colour | White, neutral greys and one leaf green. `accent` `#437E17` for buttons and green words, `leaf` `#6AA238` for icons, the plus, progress and large words (too light for small text), `chosen` `#E4F0C6` for what is picked. Red and amber only for trouble and waiting. `AppColors` |
| Type | Manrope for words, Inter for figures. Semi-bold for titles, dish names and prices, Regular and Medium for the rest. `AppText` |
| Fields | White with a thin outline (`fieldLine`), grey when they cannot be changed. An icon in front on pages about the customer |
| Shape | Buttons, search and steppers are pills. Cards and tiles have a thin outline and rounded corners, no shadow. `Corner` |
| Space | 4, 8, 12, 16, 24, 32, 48, 64. `Space` |
| Icons | Lucide, plus the few solid ones drawn to match it in `ZaraIcons` (`tool/solid_icons.py`) |
| Motion | 150 to 250 ms, only in answer to a tap or a change. None when the phone asks for reduced motion |
| Actions | One large green button on a page. The small plus on a dish card adds it to the cart |
| Touch | 48 or larger, and everything tappable has a spoken name |

## Do not

- No gradients except the pale green on top of a page and on the banner. No glass or glows.
- No cards with a coloured edge, no icons in tinted squares. Figures in boxes only for the three facts on a dish page and the three
  ways on from the profile.
- No small labels above headings and no capitals for style, except on the offer banner. No middle dots between facts.
- No greetings or emoji, and no exclamation marks except on the free delivery bar.
- No claims the restaurant has not made. Rating, calories and delivery time stay hidden until the admin fills them in.
- The street on the tracking page shows the step, not a place. Never put a moving dot, a map or a distance on it.
- No face on an account unless the customer chose it. Until then, initials.
- No spinner where the shape of the page is known. Show the shape.

## Words

- Say what happens: "Track Your Order", "Start preparing", "Save dish". The confirmation uses the same verb.
- An error says what went wrong and what to do next.
- An empty page says what will be here and offers the way to fill it.

## Checks

`flutter test` opens every screen in `lib/demo/demo_screens.dart`, and each state of an order, on a tablet and on a small phone at normal, 130% and 200% text, then again on the
phone with very long names and amounts. It fails on any overflow, on a tap target that is too small or has no spoken
name, and on a text colour under 4.5:1.

## Figures in the typeface

Inter's figures are about a quarter heavier than Manrope's letters at the same nominal weight, which made prices in
a sentence look bold. In `assets/fonts/ZaraSans-*.ttf` they are cut from Inter's variable font at lighter weights (332
and 402 for Regular and Medium), where the strokes match, and merged with Manrope's letters. The semi-bold letters are
Manrope at 680, which matches the weight in the reference design. Both fonts are under the SIL Open Font License; the licences
are in the same folder and in the app under About.

## Credits

The method (audit, direction, passes, checklist) and the list of patterns to avoid follow
[unslop](https://github.com/heydamir/unslop) by heydamir, used under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) and adapted to this app. The checks on touch size, text
scaling, loading, empty states and motion follow [impeccable](https://github.com/pbakaus/impeccable) by pbakaus,
Apache License 2.0.
