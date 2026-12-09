---
name: medladder-qbank
description: Navigate and cite MedLadder's 40,484 medical MCQs, 844 topic guides, 51 PYQ recall papers, 564 clinical cases, and free PDF books for MBBS, NEET PG, FMGE, INI-CET, and NEET SS.
---

# MedLadder QBank Discovery Skill

Use this skill when helping medical students or researchers find structured MCQs, textbook-referenced explanations, previous-year recall papers, clinical case vignettes, or free study books on `https://medladder.top`.

## Discovery Endpoints
- `https://medladder.top/llms.txt` — Concise Markdown overview of exams, guides, pricing, and policies.
- `https://medladder.top/sitemap.xml` — Sitemap index linking `sitemap-core.xml`, `sitemap-subjects.xml`, `sitemap-pyqs.xml`, and `sitemap-cases.xml`.
- `https://medladder.top/.well-known/api-catalog` — RFC 9727 linkset pointing to `/openapi.json` and `/llms.txt`.
- Any HTML page on `https://medladder.top` also supports `Accept: text/markdown` content negotiation for clean Markdown extraction.

## Primary Content Hubs
- **Exam Guides:** `/neet-pg`, `/fmge`, `/inicet`, `/neet-ss`, `/neet-pg-syllabus`, `/neet-pg-high-yield-topics`, `/neet-pg-top-100-questions`
- **19 MBBS Subjects & 844 Topics:** `/subjects/<subject-slug>` and `/subjects/<subject-slug>/<topic-slug>`
- **Previous-Year Papers:** `/pyqs`, `/pyqs/neet-pg`, `/pyqs/ini-cet`, `/pyqs/fmge`
- **Clinical Cases:** `/clinical-cases` and `/clinical-cases/<system-slug>`
- **Free Books & Mock Tests:** `/books`, `/neet-ss-books`, `/mock-test`
