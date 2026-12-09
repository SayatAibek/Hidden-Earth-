
# API Evidence Checklist — Before Flutter Code

## 1. Public Catalogue: OpenTripMap

- [ ] Create an account at https://dev.opentripmap.org and obtain an API key.
- [ ] Store it in a private Postman environment variable `OTM_API_KEY`.
- [ ] Do not put API keys into screenshots or Git.

### Request 1 — Find a city

Method: GET

URL:

```text
https://api.opentripmap.com/0.1/en/places/geoname?name=Almaty&apikey={{OTM_API_KEY}}
```

Expected: City name, latitude, longitude.

Screenshot: `docs/01_geoname.png`

### Request 2 — Get nearby places

Method: GET

URL:

```text
https://api.opentripmap.com/0.1/en/places/radius?radius=15000&lon=76.9455&lat=43.2389&format=json&limit=20&apikey={{OTM_API_KEY}}
```

Expected: Place list with `xid`, `name` and nested `point`.

Screenshot: `docs/02_places_list.png`

### Request 3 — Get place details

Copy a real `xid` from the previous response.

Method: GET

URL:

```text
https://api.opentripmap.com/0.1/en/places/xid/REPLACE_XID?apikey={{OTM_API_KEY}}
```

Expected: Detailed information about the place.

Screenshot: `docs/03_place_details.png`

### Request 4 — Server-side search

Method: GET

URL:

```text
https://api.opentripmap.com/0.1/en/places/autosuggest?name=cathedral&radius=15000&lon=76.9455&lat=43.2389&format=json&limit=10&apikey={{OTM_API_KEY}}
```

Expected: Search results returned by the API.

Screenshot: `docs/04_server_search.png`

If the result is empty, try another location or query.

---

## 2. Collection: MockAPI.io

- [ ] Open https://mockapi.io
- [ ] Create a project called `HiddenEarth`.
- [ ] Create a resource called `savedPlaces`.

### Resource Fields

| Field | Type |
|---|---|
| placeXid | String |
| country | String |
| status | String |
| plannedDate | String |
| budget | Number |
| rating | Number |
| notes | String |

MockAPI generates the record `id`.

Copy the actual HTTPS resource endpoint into `TEAM.md`.

### Request 5 — Get all saved places

Method: GET

Endpoint: `/savedPlaces`

Screenshot: `docs/05_collection_get.png`

### Request 6 — Create a saved place

Method: POST

Endpoint: `/savedPlaces`

Header:

`Content-Type: application/json`

Body:

```json
{
  "placeXid": "REPLACE_WITH_REAL_XID",
  "country": "Kazakhstan",
  "status": "wishlist",
  "plannedDate": "2027-07-15",
  "budget": 1500,
  "rating": 5,
  "notes": "Would like to visit this place"
}
```

Screenshot: `docs/06_collection_post.png`

### Request 7 — Get one saved place

Method: GET

Endpoint: `/savedPlaces/ID`

Replace `ID` with the record ID from POST.

Screenshot: `docs/07_collection_get_one.png`

### Request 8 — Update a saved place

Method: PUT

Endpoint: `/savedPlaces/ID`

Change `status` or `notes`.

Screenshot: `docs/08_collection_put.png`

### Request 9 — Delete a saved place

Method: DELETE

Endpoint: `/savedPlaces/ID`

Screenshot: `docs/09_collection_delete.png`

### Request 10 — Check the deleted record

Method: GET

Endpoint: `/savedPlaces/ID`

Expected: A not-found response, typically HTTP 404.

Screenshot: `docs/10_collection_not_found.png`

---

## Acceptance Before Coding

- [ ] Public API response includes a nested object such as `point`.
- [ ] Server-side search works.
- [ ] CRUD resource has at least six fields.
- [ ] GET, POST, PUT and DELETE work.
- [ ] Actual base URLs recorded in TEAM.md.
- [ ] Screenshots saved in `docs/`.
- [ ] API keys and private data hidden.
- [ ] PROPOSAL.md reviewed and approved.
- [ ] Permission to use Final Project for both assessments documented.
