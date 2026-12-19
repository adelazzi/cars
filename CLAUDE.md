# Biyasa (formerly CAR DZ) — Flutter client (project index)

Flutter mobile app ("CAR DZ") for car owners in Algeria to find stores/brands, browse products & spare parts, and place orders. GetX for state/routing/DI. Backend is a Django REST project in the sibling folder `../carbackend` (apps: ads, car, category, core, notification, order, product, review, user).

**Product vision, MVP flow ("Part request": client asks → nearby stores quote → client accepts) and the API contract shared with the backend: [docs/PRODUCT.md](docs/PRODUCT.md). Read it before feature work.**

## Commands
- Run: `flutter run` (Flutter SDK at `/home/adel/development/flutter`, Dart `^3.5.3`)
- Analyze: `flutter analyze`
- Tests: none yet (no `test/` folder)
- Scaffold a new GetX module: edit `modules = [...]` in `tesks.py`, then `python3 tesks.py` (creates controllers/bindings/views; routes must still be added by hand)
- Translations: `translatescript.py` (googletrans) syncs `assets/translations/language_{en,fr,ar}.json` with `StringsAssetsConstants` — NOTE its paths point to an old folder (`/home/adel/Desktop/frantends/crasapp/...`); fix before running.

## Layout (`lib/`)
- `main.dart` — init order: translations → locale → theme → Firebase (FCM + Crashlytics) → local notifications → `Get.put(UserController(), permanent: true)`; `ScreenUtilInit` design size 428×926, portrait only.
- `app/routes/` — `app_routes.dart` (`Routes` / `_Paths` constants) + `app_pages.dart` (GetPage list with bindings). Initial route = `AppPages.INITIAL`.
- `app/modules/<name>/{bindings,controllers,views}` — one GetX module per screen:
  splash, login, register, main (bottom nav: Home / Explore / Orders / Profile), home, explore, orders, orderdetails, profile, editprofile, addcar, cart, storedetails, productsetails, mappage, notifications, fastrequest.
- `app/modules/user_controller.dart` — global `UserController` (current user `Rx<UserModel>`, `Token`, refresh, wilaya from GPS via Nominatim).
- `app/models/frombackend/` — data models **with their own static API methods** (fetch/create/update/delete call `HttpClientService`): user, car, product, order, ads, review, notification, subcategory. `pagination_model.dart`, `api_response.dart` (`ApiResponse` + `RequestStatus`).
- `app/providers/home_provider.dart` — home data provider.
- `app/core/services/` — `http_client_service.dart` (Dio wrapper: `sendRequest`, `get/post/put/patch/delete`, error → toast), `local_storage_service.dart` (flutter_secure_storage, `DataTypes`), `local_notification_service.dart`.
- `app/core/constants/` — `end_points_constants.dart` (baseUrl `http://127.0.0.1:8000`, all API URLs), `storage_keys_constants.dart`, `strings_assets_constants.dart` (all UI strings as `"key".tr` getters), asset path constants, `wilayas.dart`.
- `app/core/styles/` — `colors.dart` (`MainColors`), text/container styles, `theme_styles.dart` (light/dark).
- `app/core/utils/` — theme, translation (en/fr/ar, `Translation` GetX translations loaded from JSON assets), validator, debouncer.
- `app/core/components/` — shared widgets: buttons, cards, inputs (dropdown, image picker, text input), toast, bottom sheets (language, password), section titles.

## Conventions
- Size everything with ScreenUtil (`.w`, `.h`, `.r`, `.sp`).
- New user-facing text: add key to all three `assets/translations/language_*.json` + a getter in `StringsAssetsConstants`; never hard-code strings.
- Identity: app name **Biyasa** (`StringsAssetsConstants.appName`). Colors via `MainColors`: navy `primaryColor`, amber `accentColor` (text on amber = `onAccentColor`), `accentSoftColor` for chips. In dark mode amber leads (navy is invisible on the dark ground). Font: Cairo, one family with weights 400–800 (`FontsFamilyAssetsConstants.family`), set as the theme default; choose weight with `FontWeight`.
- Controllers: `Rx`/`.obs` + `Obx` in views; `GetView<XController>` for screens.
- Auth token: stored in secure storage + `UserController.Token`; the Authorization header in `HttpClientService.getBaseOptions` is currently commented out.

## Integration with the backend (status as of 2026-12-19)
Auth: login → backend returns `{token, user}` (JWT access only, 1 h, no refresh) → stored in secure storage + `UserController.Token`. Splash calls `check-token/`; an expired token sends the user back to Login. The token is added **per call** as a header only in order/user/ads methods.

Wired and matching the backend:
- user: `login/`, `register/`, `logout/`, `check-token/`, `all-brands/`, `top-brands/`, `stores/`, `{id}/`, `{id}/upload-profile-image/`
- car: `POST car/api/` (add car), `DELETE car/api/{id}/`, `my-cars/{id}/`
- order: `client-orders` / `store-orders` (chosen by user type), `GET/PUT order/api/{id}/` (store accepts/refuses/completes)
- ads: `GET ads/api/` (home banner)

Placeholder paths that do NOT exist on the backend (dead code): products (`/products`), reviews (`/reviews`), notifications (`/notifications`), subcategories (`/subcategory/all`), `updateUser`/`deleteUser` (`/users/...`), `checkUserName`/`changePassword` (`/auth/...`), `Car.fetchAll/update/fetchById` (`/cars`), `deleteOrder`, ads create/update/delete.

Not built in the client yet: **creating an order** (cart, fastrequest, productsetails are empty stubs), notifications screen, map page, edit profile, product catalogue, reviews.

Gotchas:
- `OrderModel.updateOrder` sends a full PUT built from a partial `OrderModel` → fields it omits (`car_id`, `quantity`, image…) get nulled on the backend.
- Backend list endpoints are paginated (`{count, next, previous, results}`) → parse with `PaginationModel`; `ads` list wraps in `create_response` only when not paginated.

## Known rough edges (candidates for improvement)
- No tests; many `print` calls; commented-out dead code.
- Hard-coded localhost baseUrl (no env/flavor config).
- 401 handling is a stub; auth header not attached globally.
- Bottom nav labels hard-coded in English (`main_view.dart`).
- Notification channel id still `delivary_fr_app` (copied from another project).
- `Dio` instance re-created per request; deprecated `DioError` used.
