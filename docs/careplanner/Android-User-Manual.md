# CremePlanner for Android – User Manual

As of: 17 Dec 2026 · Android version 2.0

---

## Contents

1. [What CremePlanner does](#1-what-cremeplanner-does)
2. [Requirements](#2-requirements)
3. [The recipe list](#3-the-recipe-list)
4. [The recipe page](#4-the-recipe-page)
5. [Creating and editing a recipe](#5-creating-and-editing-a-recipe)
6. [Stir mode](#6-stir-mode)
7. [Stirring day: several recipes together](#7-stirring-day-several-recipes-together)
8. [Batches, photos and label](#8-batches-photos-and-label)
9. [Raw materials, stock and shopping list](#9-raw-materials-stock-and-shopping-list)
10. [Reminders](#10-reminders)
11. [Settings](#11-settings)
12. [Backup, switching devices and sharing recipes](#12-backup-switching-devices-and-sharing-recipes)
13. [Privacy](#13-privacy)
14. [Frequently asked questions](#14-frequently-asked-questions)
15. [What only the iPhone has](#15-what-only-the-iphone-has)
16. [CremePlanner Pro](#16-cremeplanner-pro)

---

## 1. What CremePlanner does

CremePlanner is for natural cosmetics that you stir **yourself and for yourself**: shower gel, cream, lotion, face wash, deodorant, lip balm. The recipes appear in the app just as you know them from books – in phases, with measuring spoons and drops – and CremePlanner works out the rest:

- The **grams** for every ingredient, including measuring spoons and drops, and the **total weight** of the batch.
- The **INCI list** for the label, sorted by weight.
- The **shelf life** for the preservation you choose, with a date.
- **Hints** when a share is outside the usual range or an ingredient makes the product spoil sooner.

The Android app calculates exactly like the app on iPhone and iPad. It has intermediates, choices, stir mode, stirring day, batches with a label, stock and shopping list, reminders and the recipe import from text, photos and web pages. What only the iPhone has is listed in [chapter 15](#15-what-only-the-iphone-has).

> CremePlanner is intended for your **own use**. The app's hints are no substitute for a safety assessment; anyone who gives away or sells cosmetics needs one under the EU Cosmetics Regulation.

### Quick start: your first batch in five steps

1. Create a recipe with **+** in the recipe list.
2. Open the recipe and pick fragrance and preservation under **Choices**; under **Batch size** you set how much you want to stir.
3. Tap **Stir**: stir mode first shows everything you need to have at hand, then each step with its temperature and timer.
4. At the end, tap **Make batch**. The batch gets its use-by date, and the raw materials are taken off the stock.
5. In the **Batches** tab, open the batch and print or share the label for the jar with **Print or share label**.

---

## 2. Requirements

| Item | Value |
|------|-------|
| Devices | Android phones with Android 9 or later |
| Languages | German, English, French (following the phone's language) |
| Account | none |
| Data | stays on the phone; a backup file takes it to another device |
| Permissions | Notifications (reminders, timers), Camera (only for photos), “Alarms & reminders” (optional, for reminders to the minute) |

On first launch, CremePlanner creates **42 starter raw materials**, from water through oils, butters and emulsifiers to preservatives and fragrance oils – with INCI names, density and drop size.

---

## 3. The recipe list

At the bottom you switch between the three tabs **Recipes**, **Batches** and **Raw materials**.

![The recipe list with search, chips and the sections Products and Intermediates](images/android/rezepte.png)

*The recipe list: “+” and the ⋮ menu at the top, below them search and chips, then the products and the intermediates.*

- **Search:** by name, tag or raw material (“Jojoba” finds all recipes with jojoba oil).
- **Chips:** ★ Favourites, the product types (Surfactant product, Emulsion, Gel, Water-free) and your tags. One tap turns the filter on, a second one turns it off.
- **Products** are what you use; **Intermediates** are what you make in advance for other recipes, for example an oil phase.
- **+** creates a new recipe.
- **⋮** contains **Save**, **Restore** and **Settings**.

---

## 4. The recipe page

![The recipe page of a deodorant roller with batch size and ingredients in millilitres, teaspoons and drops, with grams](images/android/rezept.png)

*The recipe page: batch size, “Stir”, “Make batch” and every ingredient in the recipe's unit, with grams below.*

- **Choices** (if the recipe has any): fragrance, optional parts, alternatives and the preservation. Shelf life and grams follow at once.
- **Batch size:** a multiple of the recipe in quarters, or pieces if the recipe gives a piece count (lip balm: 4 pieces). **Fill a jar (ml):** enter what your jar holds and the batch size adjusts so it is filled; below it says how many millilitres the batch makes.
- **Intermediates are enough for …** shows how many batches your stock of oil phase is still enough for.
- **Stir** opens stir mode ([chapter 6](#6-stir-mode)); **Make batch** records the batch without stir mode.
- **Missing from stock:** raw materials the stock doesn't have enough of, with **Add to shopping list**.
- The **Ingredients** per part, in the recipe's unit and in grams. “≈” means estimated: the raw material has no density or drop size.

![The result with total weight, shelf life, INCI list and the steps of the method](images/android/rezept-ergebnis.png)

*Further down: total weight, shelf life with date, target pH, the INCI list, hints and the steps.*

Also **Cost** – what the batch costs and the price per 100 g, from price and pack size of the raw materials; without a price for every material “≈” precedes it –, **Preservation** – what preserves the batch and at which pH the preservative works, for water-free recipes the note that none is needed – and **Fragrance allergens to declare**: the allergens from essential oils and preservatives (Linalool, Limonene, Citral, Geraniol, Benzyl Alcohol …) that pass the EU threshold (0.001 % in products that stay on the skin, 0.01 % in rinsed-off ones), with share and source. They go at the end of the INCI list on the label. If a recipe aims at a pH where the preservative does not work, the hints say so. Once a batch of the recipe has a measured pH, **pH over time** follows: the values of the last twelve batches as dots, the target pH as a green band. For emulsions with oil and emulsifier, **HLB** follows: what the oil phase needs (the weighted average of the required HLB values) and what the emulsifiers give – more than 1 apart shows in red, and with two emulsifiers the app suggests a split that matches –, plus the emulsifier's share of the oil phase (usually 20–25 %) and raw materials without an HLB value. A guide, no guarantee that the emulsion holds. The HLB check is part of CremePlanner Pro; without Pro, **HLB check** with the **PRO** badge appears in its place.

At the top right, ☆/★ makes the recipe a favourite. The **⋮** menu contains **Edit**, **Create variant** (a branch of the recipe, “Handcreme V1”, indented under the original in the list; the variant shows **Variant of** and the differences of the formula at the top, the original its **Variants**), **Share recipe** ([chapter 12](#12-backup-switching-devices-and-sharing-recipes)) and **Delete recipe**. If an intermediate is still used in other recipes, the app tells you before deleting it.

---

## 5. Creating and editing a recipe

![The editor with name, product type, intermediate, piece count and the first part](images/android/editor.png)

*The editor: the basics at the top, below them the parts with their ingredients.*

- **Basics:** name, product type, whether it is an **Intermediate** (then with its own shelf life in days) and a **piece count** if the recipe makes pieces.
- **Parts** group ingredients together (water phase, oil phase, actives). The **Kind** is *always*, *optional* (with a condition, e.g. “for dry skin”) or *one of a choice* (with a group, e.g. “Fragrance”: one of the parts in this group).
- **Tapping an ingredient** opens its page: raw material or intermediate, amount (with “to” for ranges), unit (g, ml, MS, tsp, tbsp, dr., pc.), “approx.”, “only when chosen”, the raw material's dosing rule and **Alternatives** – one or more ingredients that replace it completely. At the bottom, **Remove ingredient**.
- **Formula in percent** (switch under the basic data): all amounts are converted into grams, their total is the **Batch size in grams**, and each ingredient takes its **Share in %**. **Fill the rest with** gives one ingredient of a fixed part – usually water – whatever is missing up to 100 % (“fills up to 100 %”). The **Total** counts fixed parts, the first of each choice and the first preservation option; if it is not 100 %, it shows in red. Another batch size recalculates the grams, the percentages stay. Amounts are saved in grams, so the recipe page, batches and backups read the recipe like any other. The formula in percent is part of CremePlanner Pro ([chapter 16](#16-cremeplanner-pro)); without Pro, the editor shows the grams.
- **Fragrance blends:** a recipe with the switch **Fragrance blend to put into other recipes** is a fragrance blend of your own, its amounts for 100 g of product. It appears in the list under **Fragrance blends**, without stirring and batch. In the editor of another recipe, **Add fragrance blend** puts it in as a fragrance part, converted to that recipe's size (at 200 g, 10 drops become 20); if there are already scents to choose from, it joins their group. The part is a copy; its oils count for allergens, stock and shopping list like any raw material. Creating and adding fragrance blends is part of CremePlanner Pro – without Pro, the entry reads “Add fragrance blend · PRO” –; existing blends stay readable in the list.
- **Preservation:** each option with name, shelf life in days, storage and preservatives. In a preservation option, a preservative can **replace** an ingredient (Basiswasser replaces 11 ml of water).
- **Method:** each step has its own page with text, temperature (heat to / cool to), waiting in minutes (becomes a timer), resting in hours (becomes a reminder), the ingredients added (preservatives included), the steps it waits for and tips “What to do if …”. **Move up**, **Move down** and **Delete step** are at the bottom of the page.
- **Photo**, **Tags** (separated by commas) and **Notes** with source.

**Save** keeps the recipe; **Cancel** discards the changes.

### Importing a recipe

Beside **New recipe**, the recipe list's **+** offers three ways to read a recipe in:

- **Import from text:** paste ingredients and method into the **Recipe text** field, for instance from a note or an email.
- **Import from photos:** take a photo of a book page or a slip of paper or choose one, several pages one after the other. The text is recognised on the phone and appears in the field for you to check; the photos never leave the device.
- **Import from web page:** enter the **Address of the recipe page**. The page is loaded on the phone; only its text goes to the analysis.

**Analyze** sends the text to the analysis (internet needed, up to a minute). **Found** then lists the recipe and its intermediates; **Already there** means an identical intermediate is used, stock included. **New raw materials** are created – add density and INCI names under Raw materials. **Please check** names ingredients without an amount. **Keep and edit** opens the recipe in the editor, and only **Save** keeps it; **Try again** starts over.

---

## 6. Stir mode

**Stir** on the recipe page opens stir mode. The phone stays on while it is open. It only closes with **End** – the back button doesn't end it by accident.

![Have at hand: all ingredients with amount and grams to tick off](images/android/ruehrmodus.png)

*Have at hand: whatever you tap is ticked off.*

1. **Have at hand:** all ingredients with amount and grams. Tap what you have got ready. If the recipe offers ways to preserve, **Preservation** sits below for choosing – while it is still “none”, a note says how long the batch keeps without preservation. The last step shows the choice once more; the chosen preservative then appears under **Still to stir in**.
2. **Step by step:** each page shows the steps that run side by side, with their ingredients. Depending on the step, the large button says **70 °C reached**, **Cooled to 30 °C** or **Done**.
3. **Timer:** for a step with a waiting time, **Timer … min** starts a clock. If the app is in the background, the timer reports as a notification.
4. **Resting:** **Remind in … hours** sends a notification when the product has set.
5. **Done:** the target pH to check and **Make batch**.

![A step with two cards side by side: warming the oil phase and letting the water cool down](images/android/ruehrmodus-schritt.png)

*Two steps side by side; the first one is done.*

---

## 7. Stirring day: several recipes together

If you refill used-up supplies in one go, plan a **Stirring day**: in the **Batches** tab, **Stirring day** at the top right. A dot ● in front of it shows that a plan is open.

![The stirring day with shower gel and the raw materials for the day](images/android/ruehrtag.png)

*A stirring day: the recipes, “Add recipe” and the raw materials for the whole day.*

- **Refill** suggests used-up products and empty intermediates; a tap adds them to the plan.
- **Add recipe** adds any other recipe. Tapping a recipe sets its size and choices or removes it.
- **Intermediates** that the products need and the stock doesn't have are planned in by CremePlanner itself (“Needed for the products”).
- **Raw materials for the day** adds everything up and shows what is missing, with **Add what is missing to the shopping list**.
- **Stir** first shows everything that is heated together – for instance in one water bath – then recipe by recipe. At the end, **Make all batches** records all batches at once.
- **Discard plan** deletes the plan without making anything.

The plan is kept: you can plan it today and stir tomorrow.

---

## 8. Batches, photos and label

![The batches: Stock, Made and Used up](images/android/chargen.png)

*The Batches tab: at the top the stock of intermediates with what is left in grams, then the products, at the bottom the used-up ones.*

At the top, **Expires soon** lists batches and raw materials that expire within the next two weeks. Each batch shows until when it keeps – in orange from a week before, in red after that.

![A batch with label, photo, date made, shelf life and “Used up”](images/android/charge.png)

*The page of a batch.*

- **Print or share label** opens the label.
- **Stir again** starts the stir mode with the same batch size and choices as this batch.
- **Photo:** **Take photo** (the first time, Android asks for the camera), **Choose photo** or **Remove photo**. You set photos of recipes in the editor.
- **Keeps until** can be changed.
- **Used up** for an empty jar: the batch sends no more reminders and appears in the stirring day's “Refill” suggestion. For an intermediate, **Left (g)** appears instead.
- **Used** shows what the batch took from the stock.
- **Observations:** pH value, stars and notes.
- **Delete batch** asks whether the stock should be given back – that is right if the batch was never actually stirred. If it has been used, choose **Delete only** or, better, **Used up**.

**Save** at the top right keeps your changes.

![The 90 × 55 mm label with name, dates, weight, storage and INCI list](images/android/etikett.png)

*The label with a note about raw materials without INCI names.*

The **label** (90 × 55 mm) contains the name, the dates made and use-by, the weight, storage and the INCI list, with the fragrance allergens to declare at its end. If INCI names are missing, the trade name appears instead; add them under Raw materials. **Print or share** creates a PDF in label size and opens Android's share sheet – in it, **Print** or an app to pass it on. In the print dialog you set the paper size, for label sheets the size of the sheet, for instance.

**Looking again:** after 1, 4 and 12 weeks CremePlanner reminds you to check a batch's smell, colour and texture. **Note observation** on the batch page asks “Unchanged” or “What has changed?” and saves at once; below it is the next date.

**Compare batches:** once a recipe has at least two batches, this entry on its page opens the latest six compared – one section per value with a row per batch: size, choices, ingredients that went in differently, pH, rating, last observation, notes. The comparison is part of CremePlanner Pro; looking again is free.

---

## 9. Raw materials, stock and shopping list

![The raw materials by category with INCI names](images/android/rohstoffe.png)

*The Raw materials tab: by category, with INCI names; “INCI missing” in orange.*

- **Search** by name, other name or INCI.
- **+** creates a new raw material, the **shopping cart** opens the shopping list.
- On the right of each row is how much is in stock; ⚠ means that something expires soon.

![The page of a raw material with conversion, stock and the recipes that use it](images/android/rohstoff-vorrat.png)

*The page of a raw material: conversion, stock and “Used in”.*

On a raw material's page you book the **Stock** directly: amount in g or ml, optionally with a best-before date, **Add to stock**. The bin takes a bottle out again. Only raw materials with a stock are taken off when you make a batch and reported as missing.

**Edit** opens the values: name, category, other names, INCI names (with the field empty, the app suggests them for a good 150 common raw materials – **Take suggestion**), fragrance allergens with share (“Linalool 30 %, Limonene 0.5 %”, from the data sheet; the starter fragrance oils come with typical values), for preservatives “Effective at pH”, for oils, butters and waxes the “Required HLB” (the starter ones bring usual values), for emulsifiers their “HLB value”, price per pack and pack size in g or ml (for the cost of a batch), density, spooned weight, drops per ml, usual share in the product, “Makes the product spoil sooner” and a handling note. This is also where you **merge duplicate raw materials**: recipes and stock move over to the other one, and the name stays as a synonym. **Delete raw material** only works if no recipe uses it.

The **Shopping list** fills up through “Add to shopping list” on the recipe page and in the stirring day. **Bought** removes a row; the share icon at the top right sends the list as text, for example to a note.

---

## 10. Reminders

- **Batches** a week before they expire and **raw materials** in stock two weeks before they expire, each at 9 a.m.
- **Looking again** after 1, 4 and 12 weeks for every batch not used up (can be switched off in Settings: **Look at batches after 1, 4 and 12 weeks**).
- **Timers** and **resting times** of stir mode.

On first launch, Android asks whether CremePlanner may send notifications. Without the “Alarms & reminders” permission, Android may show a notification a few minutes late while the phone is idle. **Settings → To the minute** opens the page where you allow it. After the phone restarts, CremePlanner sets the reminders again by itself.

---

## 11. Settings

![The settings with reminders, backup and raw materials](images/android/einstellungen.png)

*Recipe list → ⋮ → Settings.*

- **CremePlanner Pro:** at the very top, once the purchase is offered ([chapter 16](#16-cremeplanner-pro)).
- **More apps:** **BakePlanner** (plan bread and pastry) and **CookPlanner** (cooking against the clock); a tap opens the app's page in the browser, which leads on to the Play Store. An app already on the device is left out; with both there, the section is gone.
- **Reminders:** the two switches and **To the minute**.
- **Backup:** **Save** and **Restore** ([chapter 12](#12-backup-switching-devices-and-sharing-recipes)).
- **Restore starter raw materials** brings back deleted starter raw materials; your changes to existing ones stay.
- **About CremePlanner** and **Help**: user manual, help and contact, privacy policy and legal notice in the browser; **Share user ID** sends this installation's anonymous ID through the share menu, for instance when support asks for it; **Version** gives the version and build number for bug reports.

---

## 12. Backup, switching devices and sharing recipes

### Saving and restoring

**Save** (in the recipe list's ⋮ menu or in Settings) writes recipes, raw materials, batches, stock, shopping list and photos into **one file** with the extension `.cremeplanner`. Android asks where it should go – for instance into “Downloads” or onto Google Drive.

**Restore** reads such a file via the file picker. **Everything already there stays**, only new things are added; reading in the same backup twice does no harm.

### Switching devices

The backup file is the same as on iPhone and iPad: a backup from the iPhone can be restored on Android and vice versa. This is how your recipes get from one device to the other.

### Sharing a recipe

On the recipe page, **⋮ → Share recipe** sends a single recipe as a `.cremeplanner` file through Android's share sheet, with the intermediates and raw materials it needs. Whoever receives the file reads it in with **Restore**; CremePlanner reuses existing raw materials and intermediates instead of creating them twice.

A `.cremeplanner` file can also be opened straight from Gmail or the Files app with CremePlanner; the app then reads it in as with **Restore**. If an app shows the file without its name, use **Restore**.

---

## 13. Privacy

- CremePlanner for Android has **no account** and sends your recipes, batches and stock **nowhere**; they stay on the phone.
- Only when you import a recipe does its **text** go to the analysis (a Firebase Cloud Function in the EU, signed in anonymously). Photos and web pages are read on the phone.
- A backup or a shared recipe only goes where you send it yourself.
- Photos stay on the phone and in your backups.

The full privacy policy is under **Settings → Help → Privacy Policy**.

---

## 14. Frequently asked questions

**Why is there a “≈” in front of the grams?**
A raw material has no value for the conversion (density, spooned weight or drops per ml), so CremePlanner uses an estimate for the category. Add the value under Raw materials → Edit.

**Why isn't a raw material reported as missing, even though I don't have it?**
Only raw materials for which you have entered a stock are reported and taken off.

**Can I undo a batch?**
Yes: **Delete batch → Delete, return to stock** gives the raw materials and intermediates back.

**The reminder came later than 9 a.m.**
Allow “Alarms & reminders” under **Settings → To the minute**.

**How do I get my recipes from the iPhone onto Android?**
On the iPhone, **Save**, get the file onto the Android phone (mail, Google Drive, Quick Share), and **Restore** it there.

---

## 15. What only the iPhone has

| Feature | iPhone and iPad | Android |
|---|---|---|
| Sync via iCloud between devices | available | – (backup file) |
| “Expires soon” widget | available | – |
| Siri, Shortcuts, Spotlight | available | – |
| Sharing from the browser into the app | available | – |

---

## 16. CremePlanner Pro

CremePlanner Pro is a **one-time purchase** – buy once, use for good, no subscription. The purchase runs through Google Play and applies to all Android devices with your Google account. A purchase on the iPhone does not apply on Android, and a purchase on Android does not apply on the iPhone.

| Pro feature | What it offers |
|---|---|
| Formula in percent | Every amount as a share of a batch size, one ingredient fills up to 100 % ([chapter 5](#5-creating-and-editing-a-recipe)) |
| HLB check | Whether a cream's emulsifiers match its oils ([chapter 4](#4-the-recipe-page)) |
| Fragrance blends | Create your own blends and add them to a recipe to match its size ([chapter 5](#5-creating-and-editing-a-recipe)) |
| Compare batches | A recipe's batches side by side ([chapter 8](#8-batches-photos-and-label)) |

**Everything you need for stirring stays free:** recipes, choices and batch size, stir mode and stirring day, batches with photos, label, shelf life, pH and looking again, raw materials with stock and HLB values, the shopping list, reminders and backup.

**If you had CremePlanner before Pro, you keep everything:** on an installation that already had CremePlanner before Pro was launched, all Pro features stay free, even without a purchase; Settings then show “Unlocked” next to **CremePlanner Pro**. The phone remembers this – after a new installation it no longer applies.

### Buying, restoring, redeeming a code

As soon as the purchase is offered, **CremePlanner Pro** appears at the very top of the settings (recipe list → ⋮ → Settings) with “Learn More” (after the purchase “Unlocked”); tapping it opens the purchase page with all Pro features. If a feature is locked without Pro, it carries the **PRO** badge – in menus, “· PRO” follows the entry, e.g. “Add fragrance blend · PRO” –, and tapping it opens the same purchase page with that feature first. There you find:

- **Unlock Pro** with the price – the purchase runs through Google Play. If the payment is not complete yet, Pro unlocks as soon as Google Play confirms it.
- **Restore Purchases** reads your Google account's purchases again, on a new phone, for example.
- A **code** is not redeemed in the app but in the Play Store under **Payments & subscriptions**; it then arrives in CremePlanner as a purchase.

What you created with Pro stays without Pro: a recipe in percent keeps its grams, a fragrance blend stays in the list, fragrance parts you added stay in the recipe.
