<div align="center">

![iOS 26](https://img.shields.io/badge/iOS-26-000000?style=flat-square&logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?style=flat-square&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-0A84FF?style=flat-square&logo=swift&logoColor=white)
![SwiftData](https://img.shields.io/badge/storage-SwiftData-5E5CE6?style=flat-square)
![Tests](https://github.com/fferhatakr/fascan/actions/workflows/tests.yml/badge.svg)

# fascan

**On-device receipt scanner for Turkish grocery receipts.**

Scan a receipt, check what was read, and see where your money goes.
No account, no server, no analytics.

<img src="docs/screenshots/demo.gif" width="258" alt="Scanning a receipt with fascan">

</div>

---

## Why

A receipt shows where you shop, when, and what you buy. Most expense apps send receipt photos to a cloud OCR service.
fascan reads them on the phone with Apple's Vision framework and keeps everything in local storage.

## Features

- Scan with the camera (VisionKit document scanner: edge detection, perspective correction) or pick a photo
- On-device text recognition with Turkish language settings and receipt-specific vocabulary
- Automatic extraction of store, date, total and line items, including discounts and two-line items
- Review screen before saving: every field is editable, and a warning appears when the item total doesn't match the printed total
- Monthly summary: month-over-month change, 6-month chart, largest receipts of the month
- Delete a single receipt or all receipts at once

## How it works

```mermaid
flowchart LR
    A[Camera<br/>VisionKit] --> C[UIImage]
    B[Photos<br/>PhotosPicker] --> C
    C --> D[Text recognition<br/>Vision]
    D --> E[Row grouping<br/>boundingBox]
    E --> F[Parsing<br/>ReceiptParser]
    F --> G[Review<br/>ReceiptDraft]
    G -->|Save| H[(SwiftData)]
```

Camera and photo library meet at a single `UIImage`, so everything after that point is written once and doesn't care where the image came from.
Step-by-step pipeline notes (in Turkish): [docs/fis-okuma-akisi.md](docs/fis-okuma-akisi.md)

## Technical decisions

**Rows are rebuilt from positions.**
Vision returns text in blocks, not in reading order: product names, VAT rates and prices can arrive as separate groups.
The parser uses each piece's `boundingBox` to group pieces on the same line, then sorts them left to right.

**`Decimal` for money.**
`Double` can't represent values like 0.1 exactly, which causes cent errors in totals. All amounts are `Decimal`,
created with `Decimal(string:)` (a literal like `642.75` would pass through `Double` first).

**Review on a value-type draft.**
OCR reads numbers well but makes mistakes in product names, so nothing is saved without the user's review.
The review screen edits a `ReceiptDraft` struct; the SwiftData model is created only on Save. Cancel leaves the database untouched.

**Turkish-aware matching.**
Store names are normalized (Turkish uppercase + diacritic folding) and matched on whole words,
so OCR output `MIGROS` matches `MİGROS`, while an address line containing `SOKAK` doesn't match `ŞOK`.

**Discounts as negative items.**
Discount lines (loyalty cards, promotions) are kept as items with a negative price, so the item total stays consistent with the printed total.

## Testing

The parser is covered by unit tests written with Swift Testing, split by topic: amounts, dates, store names, items, row grouping and drafts.
Problems found on real receipts are tracked as [GitHub Issues](https://github.com/fferhatakr/fascan/issues) and reproduced with a failing test before they are fixed.

Test data uses sanitized lines only. No real receipts, ID numbers or card details are stored in this repository.

## Privacy

The app makes no network requests, needs no account and includes no third-party SDKs.
[Privacy policy](https://fferhatakr.github.io/fascan/privacy)

## Known limitations

- Delivery-app order slips and receipts printed with cut-off edges
- Table-style receipts (name on one line, quantity and price columns on the next)
- Weighted items where the product name comes after the weight line
- OCR noise inside amounts, such as `*54. , 95`

Open problems are tracked in [Issues](https://github.com/fferhatakr/fascan/issues).

## Running

**Requirements:** Xcode 26, iOS 26

1. Clone the repository and open `fascan.xcodeproj`.
2. Choose a simulator or device and press **⌘R**.

The camera doesn't work in the simulator. Drag a receipt photo onto the simulator window to add it to Photos,
then use "Galeriden Seç" in the app. Camera scanning needs a physical iPhone.

---

<p align="center">
  Built by <a href="https://github.com/fferhatakr">Ferhat Akar</a>
</p>
