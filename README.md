# 📄 Resume Builder

A simple Flutter app to build and download a professional resume as a PDF.

---

## Screenshots

<table>
  <tr>
    <td align="center">
      <img src="screenshots/home_page.jpeg" width="180"/><br/>
      <sub>Home Page</sub>
    </td>
    <td align="center">
      <img src="screenshots/edit_page.jpeg" width="180"/><br/>
      <sub>Edit Page</sub>
    </td>
    <td align="center">
      <img src="screenshots/preview_page.jpeg" width="180"/><br/>
      <sub>Preview Page</sub>
    </td>
    <td align="center">
      <img src="screenshots/download_page.jpeg" width="180"/><br/>
      <sub>Download Page</sub>
    </td>
    <td align="center">
      <img src="screenshots/pdf_page.jpeg" width="180"/><br/>
      <sub>PDF Page</sub>
    </td>
  </tr>
</table>

---

## Features

- Fill in personal info, summary, skills, experience, and education
- Live inline validation for email and phone number
- Preview your resume before downloading
- Download as a PDF — share sheet on mobile, print dialog on web

---

## Folder Structure

```
lib/
├── main.dart
├── models/
│   └── resume_model.dart
├── screens/
│   ├── home_screen.dart
│   ├── edit_resume_screen.dart
│   └── preview_screen.dart
├── widgets/
│   ├── section_card.dart
│   └── skill_chip.dart
└── utils/
    ├── colors.dart
    └── resume_pdf_generator.dart
```

---

## Packages Used

| Package | Purpose |
|---|---|
| `pdf` | Build the PDF layout |
| `printing` | Share / download the PDF on mobile and web |

---

## Getting Started

```bash
git clone https://github.com/ap737147-stack/resume-builder-app.git
cd resume_builder
flutter pub get
flutter run
```

---

## Screenshot Setup

Place your screenshots inside a `screenshots/` folder at the root of the project:

```
resume_builder/
└── screenshots/
    ├── home_page.jpeg
    ├── edit_page.jpeg
    ├── preview_page.jpeg
    ├── download_page.jpeg
    └── pdf_page.jpeg
```