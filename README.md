# Sudha Rayarao — Profile & Job-Search Toolkit

A ready-to-personalize kit for Sudha's next role: resume, one-page resume, cover letter,
a landing page, and job-search resources. Everything is static HTML/Markdown — no build step,
no dependencies. Open `index.html` to see it all.

## What's inside
| File | What it is |
|---|---|
| `index.html` | Landing page linking to everything |
| `resume.html` | Full resume — open and click **Download PDF** (uses browser print) |
| `resume-onepage.html` | One-page version |
| `cover-letter.html` | Cover-letter template |
| `data/profile.json` | **Single source of truth** — the structured data for the resume |
| `resources/linkedin.md` | LinkedIn headline / About / checklist |
| `resources/skills-matrix.md` | Skills checklist to confirm before applying |
| `resources/brag-sheet.md` | Worksheet to capture real accomplishments |
| `resources/interview-prep.md` | Questions + STAR worksheet |
| `resources/job-tracker.md` | Application tracker |

## How to make a PDF
Open any resume page in a browser → click **⬇ Download PDF** (or Ctrl/Cmd-P) →
choose **Save as PDF** → Save. Letter size and margins are preconfigured.

## ✅ Fill-in checklist (do this before sharing)
Everything in `[brackets]` with a yellow highlight is a placeholder. Replace all of them:
- [ ] Target job title / headline
- [ ] Professional summary (your own words)
- [ ] Real job titles for Infosys, Skill Voice, Satven
- [ ] Real skills (delete the ones that aren't yours — see `skills-matrix.md`)
- [ ] 2–4 real accomplishment bullets with numbers (see `brag-sheet.md`)
- [ ] Education + certifications
- [ ] **Personal email** — not the Infosys address
- [ ] LinkedIn URL
- [ ] Confirm you're comfortable with your phone number on a public page

> Tip: fill in `data/profile.json` first, then update the three HTML documents to match
> (or ask Claude to regenerate them from the JSON).

## ⚠️ Two important notes

**1. This repo is public.** A public resume means your phone number and whatever email you
put here are visible to anyone and will be scraped. That's a normal trade-off for a public
portfolio, but if you'd rather not, either make the repo private or remove the phone number
and use a contact form / email-only.

**2. About the "screenshot the Citi laptop → auto-build" idea.** That part was intentionally
**not** built. Screenshots of a client (Citi) laptop will contain employer/client-confidential
material covered by Infosys and Citi agreements, and feeding that into an automated pipeline —
especially one that lands in a **public** repo — creates real legal and job-loss risk for Sudha.
A resume doesn't need it: it's built from her own recollection of her work and skills, which she
can describe freely (that's what `brag-sheet.md` is for).

If you want an **upload helper**, a safe version is one where *Sudha uploads her own documents*
(an existing resume, certificates, a photo) to assemble this kit — never captures of a corporate
machine's screen. Happy to build that on request.

## License
Personal use.
