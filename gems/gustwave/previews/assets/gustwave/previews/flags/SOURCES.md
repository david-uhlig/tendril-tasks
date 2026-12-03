# Flag Sources

Flags in Gustwave's previews, named after the country or union. Taken from the
inline SVGs of Flowbite's
[phone input](https://flowbite.com/docs/forms/phone-input/),
[number input](https://flowbite.com/docs/forms/number-input/),
[select](https://flowbite.com/docs/forms/select/) and
[search input](https://flowbite.com/docs/forms/search-input/) examples at
Flowbite 3.1.2, published under the
[MIT License](https://github.com/themesberg/flowbite/blob/main/LICENSE.md).

Changes to every file: the `class` and `aria-hidden` attributes are dropped
from the `<svg>`, because the preview sets them, and each `id` is prefixed with
the file name, so that flags on the same page don't share an `id`. The square
flags in `square/` also lose their `flag-icon-css-*` root `id`.

| File                       | Flowbite example                      |
|----------------------------|---------------------------------------|
| `australia.svg`            | Phone input country code              |
| `canada.svg`               | Currency input (number input)         |
| `european-union.svg`       | Currency input (number input)         |
| `france.svg`               | Phone input country code              |
| `germany.svg`              | Phone input country code              |
| `united-kingdom.svg`       | Phone input country code              |
| `united-states.svg`        | Phone input country code              |
| `square/china.svg`         | Select with dropdown, location search |
| `square/germany.svg`       | Select with dropdown, location search |
| `square/italy.svg`         | Select with dropdown, location search |
| `square/united-states.svg` | Select with dropdown, location search |
