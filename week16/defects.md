# INFOMAN1 — Week 16 (F4) Fixed Defects & Risks

## Defect 1: Padded `microchipNumber` Bypassed Service Duplicate Check
- **Symptom:** Sending `" MC-1001 "` in `POST /api/pets` bypassed the service check and returned a generic MySQL constraint message (`"Operation conflicts with existing records or database constraints"`) instead of the clear microchip conflict message.
- **Reproduction:** Call `POST /api/pets` as `MANAGER` with `microchipNumber: " MC-1001 "`.
- **Expected vs Actual:** Expected `409` `"Microchip number already exists: MC-1001"`. Actual trimmed after `existsByMicrochipNumber(...)`, hitting MySQL `uk_pet_microchip` `ERROR 1062` instead.
- **Root Cause:** `PetService.create()`, `update()`, and `patch()` checked `petRepository.existsByMicrochipNumber(...)` before trimming whitespace.
- **Fix (`webdev2/src/main/java/com/example/tasktracker/service/PetService.java`):** Trimmed `microchipNumber` before calling `existsByMicrochipNumber` / `existsByMicrochipNumberAndIdNot`.
- **Retest Result:** `ApiSecurityMockMvcTest.managerCreatePetWithPaddedDuplicateMicrochip_returns409Duplicate` passed (`409` with exact message) alongside full `13/13` Maven regression suite (`evidence/02_maven_integration_and_regression.txt`).

## Defect 2: Unsupported `sort` Parameter Caused `500 Internal Server Error`
- **Symptom:** Calling `GET /api/pets?sort=nonExistentField` returned `500 Internal Server Error` (`PropertyReferenceException`).
- **Reproduction:** Send `GET /api/pets?sort=nonExistentField` as an authenticated user.
- **Expected vs Actual:** Expected `400 Bad Request`; actual fell into `GlobalExceptionHandler.handleGeneric` (`500`).
- **Root Cause:** `PetService.findAll()` passed arbitrary `sort` strings directly to `Sort.by(...)` without an allow-list.
- **Fix (`webdev2/src/main/java/com/example/tasktracker/service/PetService.java`):** Added `ALLOWED_SORT_FIELDS` (`id`, `microchipNumber`, `name`, `species`, `breed`) and threw `400 Bad Request` (`ResponseStatusException`) for unknown fields.
- **Retest Result:** `ApiSecurityMockMvcTest.managerGetPetsInvalidSortField_returns400` passed (`400 Bad Request`) alongside full `13/13` Maven regression suite (`evidence/02_maven_integration_and_regression.txt`).

## Additional Tested Risk (Documented Honestly)
- **Previous Broad Privilege Leak (Resolved in F3):** `vetclinic_app` originally held `vetclinic_f1.*` from F1/F2 until `REVOKE ALL PRIVILEGES ON vetclinic_f1.*` was added before table-level grants in `week15/access_control.sql`.
