# CAR DZ — Product vision & MVP spec

Shared reference for the frontend (`cars/`) and backend (`carbackend/`) work. Written 2026-12-19.

## 1. The problem
In Algeria, finding a car part means driving to 3–5 stores, asking each one in person, and often paying 3–4× a fair price because you can't compare. Small neighbourhood parts stores have no online presence, so buyers can't find them.

## 2. Vision
Every car part bought in Algeria goes through CAR DZ. Short term: "ask every nearby store at once and compare their answers". Long term: the place for everything about cars in Algeria (parts, used cars, services).

Not an online store. The app connects a buyer to **physical stores near them**, shown on a map.

## 3. Users
| Role | Who | What they do in the MVP |
|---|---|---|
| **Client** | Car owner who needs a part (later also people who want to buy a car) | Registers their car(s), asks for a part, compares answers from stores, picks one, goes to the store |
| **Store** | Small or medium parts shop | Has a location on the map and the car brands it handles. Receives part requests, answers with a price or "I don't have it" |

Later (not MVP): store catalogue (stores list their parts), car sales.

## 4. MVP core flow — "Part request"
```
Client                          Backend                               Stores nearby
──────                          ───────                               ─────────────
1. pick one of my cars
2. type the part (+photo, note)
3. tap Search ───────────────▶ create PartRequest (with client GPS)
                                find stores within radius
                                (filter by car brand when possible)
                                create one Offer per store (pending)
                                push notification to each ─────────▶ 4. "New request: brake pads,
                                                                         Peugeot 208 2016"
                                                                     5. answer: price + condition
                                                       ◀──────────────    or "I don't have it"
6. sees answers arrive live:
   list + map, sorted by
   price / distance
7. accepts one offer ─────────▶ offer accepted, others closed,
                                Order created (status confirmed),
                                store notified ─────────────────────▶ 8. "Client is coming"
9. gets store phone + map
   directions, goes to store
10. (later) store marks the order completed, client leaves a review
```

### Rules (proposed defaults, adjust as needed)
- **Radius:** start at 10 km. If fewer than 3 stores match, widen to 25 km, then to the whole wilaya.
- **Matching:** a store gets the request when it is in the radius **and** (it has no brands set **or** its `brands` include the car's mark). `disponible=False` stores are skipped.
- **Expiry:** a request stays open 24 h. Pending offers then become `expired`.
- **Limits:** a client can have at most 5 open requests. Prevents spam to stores.
- **Privacy:** the client's phone number is shown to a store only after the client accepts that store's offer.
- **Accepting is final:** before accepting, the app shows a clear warning ("By accepting, you commit to going to this store to buy the part. You can't cancel after this."). After accepting there is no cancel button for the client. The client can still cancel a request **before** accepting any offer.
- **Prices are private:** a store sees only its own answer, never other stores' prices.
- **No delivery in the MVP:** the client always goes to the store. Delivery comes in a later phase.
- **Everything is free** at launch (see section 9).
- **Store answer has to take seconds:** price, condition (new / used), quality (original / copy), in stock now or "in X days", optional note. Two taps for "I don't have it".

## 5. What changes in the code

### Backend (`carbackend/`)
1. **Store location:** add `latitude` and `longitude` to `User`. Stores set them at signup or in their profile by placing a pin on the map.
2. **New app `partrequest`** with real ForeignKeys:
   - `PartRequest`: client→User, car→Car (nullable), part_name, description, image (optional), subcategory→SubCategory (optional), latitude, longitude, wilaya, radius_km, status (`open` / `closed` / `expired` / `cancelled`), accepted_offer→Offer (nullable), created_at, expires_at.
   - `Offer`: request→PartRequest, store→User, status (`pending` / `quoted` / `unavailable` / `accepted` / `rejected` / `expired`), price, condition (`new` / `used`), quality (`original` / `copy`), availability_days (0 = in stock), note, distance_km (stored when created), responded_at.
3. **Distance:** Haversine in Python is enough for the MVP with SQLite (filter with a rough lat/lng box first, then exact distance). Move to PostgreSQL + PostGIS before scaling.
4. **Notifications:** send FCM **data** payloads with a `type` field (`new_request`, `new_offer`, `offer_accepted`, `request_expired`) and the id, so the app opens the right screen. Also save each one as a `Notification` row for the in-app inbox.
5. **Accepting an offer creates an `Order`** (store_id, car_id, product_name, total_price = offer price, status `confirmed`). The existing Orders screens keep working.
6. **Foundations to fix first:** permissions on all viewsets, the `create_response` bug in notifications, a full `requirements.txt`, migrations in git, `SECRET_KEY`/`DEBUG` from environment variables, a token refresh endpoint.

### Frontend (`cars/`)
1. **Foundations:** send the auth header from `HttpClientService` on every request, refresh the token or log out cleanly on 401, read `baseUrl` from config, delete the placeholder API methods.
2. **Client:** "Search a part" screen (replaces the empty `fastrequest` module): choose car → part name / photo / note → send. Then a "My requests" list and a request detail screen with the offers (list + map, sort by price/distance) and an Accept button.
3. **Store:** "Incoming requests" inbox and a quick answer sheet (price, condition, quality, availability, or "I don't have it"). Store location picker on signup and in the profile.
4. **Notifications:** handle the FCM `type` field and open the right screen (fixes the TODO in `main.dart`). Build the notifications screen (currently empty).
5. **Map:** the `mappage` module shows stores and offers (MVP: pins + distance + directions via `url_launcher`).

## 6. API contract (the frontend and backend forks must both follow this)
All under `/request/api/`, JWT required. Lists are paginated (`{count, next, previous, results}`).

| Method & path | Who | Body / result |
|---|---|---|
| `POST /request/api/` | client | `{car_id, part_name, description?, subcategory_id?, image?, latitude, longitude}` → request object with `stores_notified` count |
| `GET /request/api/mine/` | client | my requests, newest first, each with `offers_quoted` count |
| `GET /request/api/{id}/` | client (owner) | request + `offers[]`: only `quoted`/`accepted` ones, each with `store {id, name, latitude, longitude, rating}`, `distance_km`, price, condition, quality, availability_days, note |
| `POST /request/api/{id}/accept/` | client | `{offer_id}` → accepted offer + `store.phone_number` + created `order_id` |
| `POST /request/api/{id}/cancel/` | client | only while no offer is accepted (else 400). Closes the request, pending offers become `expired` |
| `GET /request/api/inbox/` | store | my offers, `pending` first, each with request info (part, description, image, car mark/model/year/energie, distance_km) |
| `POST /request/api/offers/{id}/quote/` | store | `{price, condition, quality, availability_days, note?}` |
| `POST /request/api/offers/{id}/unavailable/` | store | marks "I don't have it" |
| `PUT /user/api/update/` | store | now also accepts `latitude`, `longitude` |

Push payload: `data: {type, request_id?, offer_id?, order_id?}` plus a normal notification title/body.

## 7. Roadmap
| Phase | Content |
|---|---|
| **0 — Foundations** | Security & auth fixes on both sides, clean API layer, store location fields |
| **1 — MVP** | Part request → offers → accept → order, store inbox, push notifications, basic map |
| **2 — Map experience** | Stores and offers on a live map, clustering, "open now", directions, radius slider |
| **3 — Trust** | Reviews after completed orders, verified stores badge, store response rate & speed shown to clients |
| **4 — Store catalogue** | Stores list parts with prices → instant answers without waiting |
| **5 — Growth** | Used car listings, delivery partners, premium store plans (`premuim` field already exists) |

## 8. Ideas & advice
- **Fair price indicator:** every quote is a real price for a real part in a real wilaya. Over time, show "typical price for this part: 4 500–6 000 DA". This attacks the 3× overpricing problem directly and nobody else in Algeria has this data.
- **Part names in Darija / French / Arabic:** the same part has several names (e.g. "plaquettes", "فرامل", "freins"). Build a small synonym dictionary early so search and matching work.
- **Identify the car precisely:** add engine code / VIN (optional) to `Car`. Stores answer faster and more correctly when they know the exact version.
- **Photo of the part:** many clients don't know the name. A photo is often the most useful field.
- **Store side must be very light:** many owners will use cheap phones and little data. Big buttons, fast answers, maybe a WhatsApp-style feel.
- **Rank stores by reliability:** stores that answer fast and accurately get notified first. Stores that never answer get notified less. Keeps the network healthy.
- **Onboarding stores is the real challenge:** the app is useless in a wilaya with no stores. Launch one city at a time and sign stores up in person.

## 9. Business model
**Decision (2026-12-19):** the app is completely free for everyone for about the first 6 months. The goal is to build the community (clients and stores) as fast as possible. No payment code in the MVP.

**Plan after the free period (user's idea):** give each store a report of what the app brought them in 6 months, then switch to paid — commission per order or subscription (not decided).

**Examples researched (2026-12-19):**
| Platform | Market | Model | What they charge |
|---|---|---|---|
| inDrive (our inspiration) | Ride-hailing, worldwide | Rider proposes price, drivers accept/counter | Launched cities with **0 % commission** (Nepal: ~6 months free; Botswana: free 2019–2024), then ~5–10 % from drivers |
| 1st Choice Spares | UK used parts | Buyer posts a part request, a network of 200+ breakers send quotes | Free for buyers; site only locates parts, doesn't sell |
| Thumbtack / Bark | Local services, US/UK | Customer posts a job, pros respond | **Pay per lead**: pros buy credits to contact a customer. Main complaint: paying for leads that never answer |
| Alibaba RFQ | B2B worldwide | Buyer posts a request for quote, suppliers quote | Suppliers need a **paid membership**; each tier gives a monthly quota of quotes (20 / 40 / 60) |
| Drivak, Qtaa, التشاليح | Saudi Arabia | Part request (car, VIN, photo) → dealers/scrapyards send prices, condition, warranty | Same idea as ours; fees not public |
| Dawwr, Ringaat, Tawfiqia | Egypt | Request a part → nearby stores send prices | Same idea; Dawwr (nearest stores and workshops) still in beta |
| Ouedkniss | Algeria | Classifieds; parts stores have "boutiques" with product lists | Store packs; not request-based, no map/nearest-store matching |

**Conclusion:** the idea is proven in Saudi Arabia and Egypt, and nobody does it in Algeria yet. Ouedkniss is the closest local alternative.

**Recommendation (proposed, not decided):**
1. **Start with a store subscription that has a free tier** (Alibaba model). Free stores can answer a limited number of requests a month (e.g. 20). A paid plan gives unlimited answers, priority notification, bigger radius, a badge and monthly stats. Prices to be tested with real stores; the 6-month report gives the argument ("40 clients this month = X DA per client").
2. **Optional: prepaid credits for stores that refuse a subscription** (Bark / inDrive balance model). A small fixed fee is taken from the store's balance only when a client **accepts** its offer, refunded if the store reports a no-show. This is a "commission" that works with cash sales, because the accepted offer happens inside the app.
3. **Avoid a % commission on the sale price for now.** The money changes hands in cash inside the store, so the app can't collect it. It also pushes stores to tell clients "call me directly next time".
4. **Take a real % commission only once delivery and in-app payment exist** (Phase 5), because then the money passes through the app.
5. **Tell stores from day one** that the app is "free during launch", so the switch to paid is not a surprise.

**General advice:**
- **Charge stores, never clients.** Clients are the reason stores join; any cost on their side slows growth.
- **Don't take a commission on sales.** The sale happens in cash inside the store, so the app can't see or enforce it. A commission model would push stores to make deals outside the app.
- **Best fit: a store subscription (freemium).** Free stores keep receiving requests. A paid plan (the `premuim` field already exists) gets: notified first, a bigger radius, a "Premium / Verified" badge, a store page with photos, monthly statistics.
- **Second source: featured placement.** Stores pay to appear at the top of the map or in the home banner (the `Ad` model already exists).
- **Payment in Algeria:** Edahabia / CIB card payment through a local gateway (e.g. Chargily Pay), BaridiMob transfer, or cash collected by field agents at first.
- **Prepare now, at no cost:** record per store how many requests it received, answered and won. After 6 months you can show a store "CAR DZ brought you 40 clients this month". That number is what convinces them to pay.

## 10. Mechanics (later, not in the MVP)
**Decision:** skipped for now to keep the MVP simple.

**Advice:**
- **Mechanics can use the app today as clients.** They buy parts every day for their customers' cars and are probably the heaviest users you'll get. A client can already register several cars, so a mechanic can add a customer's car and send a request. Target them early: they bring volume and spread the word.
- **Later, a `mechanic` role** (`user_type` is already a choice field, so adding it is a small change): a profile on the map with specialities (engine, electrics, bodywork…), reviews, and "find a mechanic near me".
- **Natural link with parts:** after accepting an offer, suggest nearby mechanics who can fit the part. A mechanic could also order the part directly for a client's car.
- **Keep it out of the code now,** but avoid choices that block it (e.g. don't assume only two user types everywhere: use the constants, not `!= 'client'`).

## 11. Decisions log
| Date | Decision |
|---|---|
| 2026-12-19 | Accepting an offer is final; the client sees a warning first and cannot cancel afterwards |
| 2026-12-19 | Stores never see other stores' prices |
| 2026-12-19 | No delivery in the MVP; the client goes to the store |
| 2026-12-19 | Everything free for ~6 months; monetization comes after |
| 2026-12-19 | Mechanics role postponed until after the MVP |
| 2026-12-19 | Identity: app name **Biyasa** (بياسة, Darija for "a part"); "Night garage" palette — navy `#0E1B2C` + amber `#F5A524` on ground `#F6F5F2`; font Cairo (Latin + Arabic); tagline "Ask once. Nearby stores answer." Board: https://claude.ai/artifact/AGBgpF1WrfmZ5SfsgcGRAd |
| 2026-12-19 | Paid model (subscription, credits or commission) decided later, before the free period ends. MVP still records per-store requests received / answered / won for the 6-month report |

## 12. Open questions
- Which city to launch in first?
- What happens if a client accepts and never shows up? (Proposed for later: the store can report a no-show; repeated no-shows limit the client's requests.)
