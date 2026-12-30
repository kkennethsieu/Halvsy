<img width="1920" height="1080" alt="halvsy-screens" src="https://github.com/user-attachments/assets/2596edae-42e2-4389-a627-2fda9c4ea26b" />
# Halvsy

**Scan a receipt, tap who had what, and request everyone's share on Venmo.**

Halvsy is an iOS app that turns a photo of a restaurant receipt into an itemized split. It reads the receipt on-device with Apple's Vision framework, parses the items with a mix of rules and Apple's on-device Foundation Models, checks the result against the receipt's own math, and calculates exactly what each person owes, tax and tip included, down to the cent.

![Halvsy screens: scan, assign and summary](docs/halvsy-screens.jpg)

### Demo
https://github.com/user-attachments/assets/6e953fe5-6eb5-457d-b55b-3f29e15fe6f0


[Download the demo video](docs/timeline-halvsy.mp4)

---

## Features

- **Scan or import a receipt:** document camera or photo library
- **Automatic parsing:** items, quantities, subtotal, tax, tip/gratuity and total
- **Self-checking:** the app compares the parsed items against the printed subtotal and warns you, showing how much is missing or extra, when something doesn't add up
- **Tap to assign:** give an item to one person or share it between several; shared items are split evenly
- **Fair tax and tip:** split in proportion to what each person ordered, with penny rounding so the shares always add up to the exact total
- **Tip presets or a custom dollar amount**
- **Edit anything:** add, rename, re-price or delete items, and see the original receipt photo while you edit
- **Request payment:** open Venmo with the amount and note already filled in, or text each person their share
- **Saved splits and contacts:** past splits and the people you split with are saved on your device
- **Try it without a receipt:** a built-in sample receipt runs the full flow

## How it works

```
Photo
  │
  ├─ 1. Flatten        DetectDocumentSegmentationRequest finds the receipt,
  │                    then a perspective correction straightens and crops it
  │
  ├─ 2. Read           RecognizeDocumentsRequest returns each text line
  │                    with its position on the page
  │
  ├─ 3. Group rows     Lines are grouped into rows using the receipt's angle
  │                    (from each line's corners), so an item's name and its
  │                    price end up in the same row even on a tilted photo
  │
  ├─ 4. Parse          Two parsers run in parallel:
  │                    • Foundation Models: on-device LLM with @Generable output
  │                    • Rule parser: keywords (subtotal, tax, tip, total…)
  │
  ├─ 5. Verify         A result is only accepted if it checks out:
  │                    • items add up to the subtotal (or items + tax + tip = total)
  │                    • every AI price actually appears in the scanned text
  │                    • it has a subtotal or total, so it's actually a receipt
  │
  └─ 6. Split          Decimal math → per-person items, tax share and tip share
```

### Why two parsers?

Receipts are messy: modifier lines ("Mild", "Combo Side"), menu numbers ("#6"), suggested-tip tables, OCR misreads. The **on-device language model** is much better at understanding them, but it isn't available on every device and can make mistakes. The **rule parser** is instant and works everywhere.

So the app follows one principle: **the AI suggests, the code checks.** The model's output is never trusted on its own. It has to add up to the receipt's printed totals, and every price it returns must appear in the OCR text. Before anything is sent to the model, payment details (card numbers, phone numbers, staff names) and everything below the total are filtered out. When neither parser's result adds up, the user sees a clear warning instead of a silently wrong split.

### Money

All amounts use `Decimal`, never `Double`, and are rounded to cents at every boundary (parsing, AI output, URLs). The split calculator distributes leftover pennies so the per-person totals always add up to the grand total exactly.

## Tech

| Area | Used |
|---|---|
| UI | SwiftUI, `NavigationStack` with typed routes, `@Observable`, custom `Layout` (flow layout for people chips) |
| Text recognition | Vision: `RecognizeDocumentsRequest`, `DetectDocumentSegmentationRequest`, `RecognizeTextRequest` |
| Image processing | Core Image perspective correction |
| On-device AI | Foundation Models: `LanguageModelSession`, `@Generable`, `@Guide`, greedy sampling |
| Persistence | SwiftData (`SplitRecord`, `Friend`), `@AppStorage` for the user's profile |
| Camera | VisionKit `VNDocumentCameraViewController` wrapped with `UIViewControllerRepresentable` |
| Messaging | MessageUI (`MFMessageComposeViewController`), Venmo deep links |
| Testing | Swift Testing (`@Test`, `#expect`) |

## Project structure

```
receipt-parser/
├── App/              App entry point and navigation routes
├── DesignSystem/     Colors, spacing, typography, button styles, view modifiers
├── Components/       Reusable views (avatars, amount rows, banners, splash screen…)
├── Features/
│   ├── Home/         Saved splits, scanning, profile
│   ├── PeopleScreen/ Who's splitting, saved-friend suggestions, contact info
│   ├── Assign/       Item cards, tax & tip, item editor
│   └── Summary/      Per-person totals, Venmo requests, texting
├── Models/           Receipt, Person, SplitSession, SplitRecord, Friend
├── Scanning/         Flatten, row grouping, rule parser, scanner
│   └── AI/           Foundation Models parser and @Generable types
└── Splitting/        Split calculator, Venmo links
receipt-parserTests/  Parser, split calculator and assignment tests
```

**Architecture notes**

- **`SplitSession`** is the live, editable copy of a split used while you work; **`SplitRecord`** is the saved SwiftData copy. Changes are autosaved from the session into the record.
- Views follow one-way data flow: values go down, user actions come back up through closures.
- Only what the user changes is stored (items, people, assignments, tip). Everything else (tax per person, totals, the parse check) is computed.

## Requirements

- iOS 26 or later
- Xcode 26 or later
- The AI parser needs a device with Apple Intelligence turned on. Without it, the app automatically uses the rule parser.

## Running the project

```bash
git clone https://github.com/YOUR-USERNAME/halvsy.git
open halvsy/receipt-parser.xcodeproj
```

Select an iPhone simulator or device and press **⌘R**. In the simulator, use **Try a sample receipt** on the home screen or pick a receipt photo from the library. The document camera only works on a physical device.

Run the tests with **⌘U**.

## Privacy

Everything happens on your device: text recognition, parsing, the AI model and storage. Receipt photos, splits and contacts are never uploaded, and the app collects no data.

## Roadmap

- **Group self-assign:** share a link so each person picks their own items (App Clip + sync)
- Home screen sections and search
- Reading the receipt date automatically
- More parser test cases from real receipts

---

*Halvsy is not affiliated with Venmo.*
