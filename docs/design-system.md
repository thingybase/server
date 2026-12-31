# Thingybase Design System

How app pages look and hold together. Read this before building a new page so
it fits the rest of the app. Everything here is derived from the current
component library — when in doubt, open the component and read it.

## Stack

Tailwind CSS 4 + DaisyUI 5, rendered from Phlex components. No JS framework:
Turbo Drive navigation, `broadcasts_refreshes` on models for live updates, and
one Stimulus controller (clipboard). If a design seems to need JavaScript,
redesign it as a server-rendered resource first.

## Look

Ink on paper, like the drawings. The theme is in
`app/assets/tailwind/application.css`, for light and dark:

- `primary` is ink (near black, or near white in the dark). One primary
  button a page; every other button is an outline.
- Warm greys separate things: `base-200` fills, `base-300` hairlines.
  Quiet text is `text-base-content/60`.
- `accent` (yellow) is the only colour. Use it rarely.
- No shadows or gradients. Panels are `border border-base-300`.

## Page anatomy

Every account-scoped page is a Phlex view inheriting `Views::Dashboard`,
which lays out (in order):

1. **Title block** — `Components::PageTitle`, fed by the view's
   `title`, `subtitle`, and `icon` methods. Never hand-roll an `h1`.
2. **Toolbar** — the view's optional `toolbar_template(bar)`, rendered by
   `Components::Toolbar` beside the title (under it on a phone). Say
   `bar.primary` once for the main thing to do, `bar.action` for what people
   do often, and `bar.more` for the rest, which folds into a menu. Give each
   an SF Symbol as its `icon:`. Never hand-roll buttons there: the native
   apps draw these in their own toolbar.
3. **Content** — the view's `view_template`, inside a centred `max-w-4xl`
   column. The layout owns spacing; don't add page-level margins inside
   `view_template`.

`Components::Sidebar` is the account's navigation: down the side of a wide
window and along the bottom of a phone. Its sections are the native apps'
tabs, and its list of containers is their sidebar, which they load from
`Accounts::SidebarsController` as a page of its own.

Breadcrumbs go above the title in `breadcrumb_template`. `Components::Items::Breadcrumb`
walks from the account down to an item.

## Buttons and actions

- DaisyUI buttons: `btn btn-primary` for the primary action, `btn-ghost` for
  quiet links. `LinkButton(path, :primary) { "Label" }` is the helper.
- **Group related buttons with `join`**: each button gets `class: "join-item"`
  inside a `div(class: "join")`. This is the standard action-row treatment.
- Overflow actions go in a `Menu title: "More..."` (`Components::Menu`) dropdown.
  Menu items support `enabled:` to conditionally show entries
  (`it.item(enabled: @account.move.present?) { ... }`).
- Destructive actions use `delete(record, confirm: "Are you sure?")` — a
  Turbo-method link, never `button_to`.

## Forms

All forms are Superform `DataForm` subclasses nested in their controller.
`DataForm` owns the field chrome — DaisyUI `form-control`, bold
`label-text` labels, `input input-bordered`, `select select-bordered`,
`checkbox`, and a `btn btn-primary` submit — wrapped in `flex flex-col gap-4`.

Use the DSL and don't restyle inline:

```ruby
TextField :name
TextField :expires_at, hint: 'Dates like "6 months from now" work'
SelectField :parent, [nil, collection], label: "Contained In"
CheckboxField :container
Submit { "Save" }
```

Hints render as muted labels (`label-text opacity-75`) below the field.
Select collections must be policy-scoped (`account_containers.path_options`).

## Displaying records and lists

- **Attribute/value pages** (leaf-item show pages): `DataView record do |it|`
  with `it.field(:created_at)` rows — `DataView` owns the table
  styling. Custom values take a block: `it.field(:user) { record.user.name }`.
- **Lists are composed from five parts.** Call them by name in any view or
  component; write the classes once, in the part:

  ```ruby
  Section("Use these soon") do
    Panel { items.each { |item| Row(item.name, item, icon: item.icon) } }
  end

  Tiles { rooms.each { |room| Tile(room.name, room, icon: room.icon) { room.contents } } }
  ```

  - `Section(title)` — a part of a page under a quiet heading.
  - `Panel` — a bordered box of rows with hairlines between them.
  - `Row(title, link, icon:)` — one thing in a list. `row.detail { }` adds to
    the line under the title, `row.aside { }` goes at the end. With a link
    the whole row is the link.
  - `Tiles` / `Tile(title, link, icon:) { about }` — places to go, as boxes.
    `Tile::Tall` is the big phone shortcut.
  - `Badge(:accent | :error | :quiet)` — a flag of a word or two.

  Parts take `**attributes` and merge them with `mix`, so a caller can add a
  class or `data:` without the part growing an option. A variant is a nested
  subclass (`Tile::Tall`), not a flag.
- **Items** build on those: `Components::Items::List` (containers as tiles,
  then items in rows), `Items::Row`, `Items::Expiry`, and `Items::Label`
  (a picture of the label that scans, with one-tap printing).
- `EmptyList` for the zero state — never an unstyled "no results" string.
- If a view writes the same classes twice, or a second controller needs the
  markup, it becomes a part. Not before.
- **Search**: `SearchField.new(placeholder: "Search #{name}", url:)`
  in the sidebar and on search pages.
- **Stats**: `Components::Stats` for numeric summaries; `Tab` for
  tabbed sections; `Card` / `TitleCard` for boxed content.

## Icons and vectors

Item icons are SVG vector assets (`Icon` / `VectorAsset` models) rendered
through `Components::Icon` / `Components::Vector` — note the component
`Components::Icon` wraps the `::Icon` model; qualify the model as `::Icon`
inside component code. Tinting happens server-side via
the `/vectors/hsl-:h,:s,:l/*id` route (dark-mode inversion included) — never
inline a recolored SVG or drop emoji in as icons. Items pick icons by
`icon_key` through the existing icon-picker flow (`edit :icon`).

## Layouts beyond the account app

- `Views::Focused` for one job outside of an account, like picking an account or
  answering an invitation. It has the header, but no sidebar.
- `Views::Confirmation` for signing in.
- `Views::App` for public pages, with the header and footer.
- `Views::Pages::*` for content in `app/content/pages`. A page's `layout` picks one.
- Emails are plain Phlex views, wrapped by `layouts/mailer`.

## Voice and copy

- Labels are short and verb-first: "Edit", "Select", "Label", "Move", "Copy",
  "+ Add items".
- Confirmations are plain: "Are you sure?".
- Empty states and hints explain in one sentence what the user can do, in
  plain language ("Allow items to be contained within this item. For boxes,
  shelfs and other containers.").

## Rules of thumb

1. Reuse a component from `app/components/` before writing markup.
2. Prefer DaisyUI semantic classes (`btn`, `join`, `menu`, `card`, `badge`)
   over raw Tailwind utility piles; custom styling is a last resort.
3. The layout owns page spacing; views own only their content.
4. If new UI needs JS, stop and model it as a resource instead.
