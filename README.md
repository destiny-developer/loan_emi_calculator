# Loan EMI Calculator

A small Flutter web component that estimates a reducing-balance loan EMI.

Enter a loan amount, an annual interest rate, and a tenure in months or years. Valid input shows the monthly EMI and the total interest (plus the total amount payable).

## Run locally

```bash
cd loan_emi_calculator
flutter pub get
flutter run -d chrome
```

## Build for the web

```bash
flutter build web
```

The static site is written to `build/web`.

## Calculation

Monthly rate `r = annual rate / 12 / 100`, tenure `n` in months, principal `P`:

```text
EMI = P × r × (1 + r)^n / ((1 + r)^n − 1)
```

At 0% interest, EMI is `P / n` and total interest is zero. Amounts are shown in rupees, rounded to paise. For a positive rate, total interest is the sum of the rounded monthly EMIs minus principal. If a 0% loan does not divide evenly, the final instalment absorbs the leftover paise.

## Validation

- Amount: greater than 0, at most 2 decimal places, up to ₹1,00,00,00,000
- Annual rate: 0 to 100, at most 2 decimal places
- Tenure: a whole number, 1–600 months or 1–50 years

## Tests

```bash
flutter test
```
