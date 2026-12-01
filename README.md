> [!WARNING]
> **Kora Framework is in alpha and actively being developed.**
>
> This resource is a work in progress. Features may be incomplete or unstable,
> and APIs, configuration, and behavior may change. It is not ready for production use.
>
> **Help shape Kora:** try it out, share feedback, report bugs through this
> repository’s Issues, and contribute improvements through pull requests.

# kora_dealership

Vehicle dealerships for the Kora framework: an in-game creator, customer showroom, staff sales and an owner management portal.

## Features

- `/dealershipcreator` (ACE `Config.adminPermission`, default `admin`): build dealerships (zone, vehicle list, display placements, spawn points, staff points).
- Customers swap display vehicles, test drive, buy or make offers.
- Dealership types: `public` (unlimited stock), `for_sale`, `owned` (owner, employees, balance, finite stock, offers).
- Owner portal: employees, permissions, funds, stock orders, offers and display editing.
- Tables `kora_dealerships`, `kora_dealership_management`, `kora_dealership_offers` are created by `kora_sql`; with `Config.UsePDM` a public `pdm` dealership is seeded.

## Requirements

- `kora_lib`
- `kora_sql`
- `kora_core`
- `kora_target`
- `kora_vehiclekeys`

## Installation

1. Install with the [Kora installer](https://github.com/KoraFiveM/kora-installer) or the [txAdmin recipe](https://github.com/KoraFiveM/txAdminRecipe) (the normal path), or copy this folder into your `resources` directory.
2. Start the requirements first, then `kora_dealership`. Grant admins the ACE named in `Config.adminPermission`, e.g. `add_ace group.admin admin allow`.
3. Add `ensure kora_dealership` to your `server.cfg` if you are not using the installer.

## Configuration

Settings live in `shared/config.lua` (caps, cooldowns, test drive length, distances) and `shared/functions.lua`. Debug output is off by default.

Full documentation: [docs/](.workspace/docs/index.md).

## Compatibility

`kora_dealership` `provide`s `qb-vehicleshop`. After every confirmed purchase it emits the server-local event `qb-vehicleshop:server:onVehiclePurchased(citizenid, model, plate)`. Stock `qb-vehicleshop` transfer-vehicle, spawn-vehicle and showroom events are not provided. See [docs/compatibility.md](.workspace/docs/compatibility.md).

## Licence

GPL-3.0, see [LICENSE](LICENSE).
