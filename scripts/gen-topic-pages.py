#!/usr/bin/env python3
"""Create /subjects/<subject>/<topic>/index.html for topics that have questions
but no page yet, using an existing topic page as the template for the shared
parts (head boilerplate, header, footer, scripts).

  python3 scripts/gen-topic-pages.py samples.json

samples.json: [{"m": module_id, "q": stem, "o": [A,B,C,D], "k": "A".."D", "e": explanation}, ...]
(plain text, up to 3 per module). Topic names, sections and counts come from
syllabus.js. Also rebuilds the topic grid + ItemList on each subject page and
adds the new URLs to sitemap.xml.
"""
import html, json, os, re, subprocess, sys, datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEMPLATE = os.path.join(ROOT, 'subjects/pharmacology/anti-manic-drugs/index.html')
TODAY = datetime.date.today().isoformat()
TODAY_H = datetime.date.today().strftime('%-d %b %Y')
SKIP_EMPTY = True

syl = json.loads(subprocess.check_output(
    ['node', '-e', "global.window={};require('./syllabus.js');process.stdout.write(JSON.stringify(window.SYLLABUS_DATA))"], cwd=ROOT))
samples = {}
for s in json.load(open(sys.argv[1])):
    samples.setdefault(s['m'], []).append(s)


def slug(v):
    return re.sub(r'^-|-$', '', re.sub(r'[^a-z0-9]+', '-', str(v or '').lower()))


def esc(v):
    return html.escape(str(v), quote=True)


def fmt(n):
    return f'{int(n):,}'


tpl = open(TEMPLATE, encoding='utf-8').read()
# Shared blocks lifted from the template.
skip_css = re.search(r'<link rel="alternate".*?</style>', tpl, re.S).group(0)
pwa = re.search(r'  <!-- PWA Support -->.*?<link rel="icon" href="/favicon.ico" sizes="any">', tpl, re.S).group(0)
fonts_css = re.search(r'  <link rel="preconnect" href="https://fonts.googleapis.com">.*?id="quiz-pro-css">', tpl, re.S).group(0)
reviewer = re.search(r'"reviewedBy": (\{.*?"@id": "https://medladder.top/editorial-team#mirbilal"\s*\})', tpl, re.S).group(1)
provider = re.search(r'"provider": (\{.*?\]\s*\})\s*\}</script>', tpl, re.S).group(1)
body_head = re.search(r'<body>.*?</header>', tpl, re.S).group(0)
total_now = fmt(sum(s['questionCount'] for s in syl))
body_head = re.sub(r'[\d,]+ MCQs</span>', f'{total_now} MCQs</span>', body_head)
exam_hubs = re.search(r'<section aria-labelledby="examHubs".*?</section>', tpl, re.S).group(0)
footer = re.search(r'    </div><footer class="credit">.*</html>\s*$', tpl, re.S).group(0)
reviewed_line = re.search(r'          <p class="ml-reviewed".*?</p>', tpl, re.S).group(0)
reviewed_line = re.sub(r'<time datetime="[^"]+">[^<]+</time>', f'<time datetime="{TODAY}">{TODAY_H}</time>', reviewed_line)

existing = set()
for subj in syl:
    for m in subj['modules']:
        if os.path.exists(os.path.join(ROOT, 'subjects', slug(subj['name']), slug(m['name']), 'index.html')):
            existing.add(m['id'])


def has_page(m):
    return m['questionCount'] > 0


def sample_html(i, s):
    opts = ''.join(f'<div class="seo-opt"><span class="letter">{L}</span><span>{esc(o)}</span></div>' for L, o in zip('ABCD', s['o']))
    k = 'ABCD'.index(s['k'])
    return (f'<article class="seo-qcard"><div class="qnum-eyebrow" style="color:var(--accent);font-size:12px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;margin-bottom:8px;">Sample MCQ #{i}</div>'
            f'<h3 style="font-size:16.5px;font-weight:700;line-height:1.45;margin:0 0 14px;color:var(--ink);">{esc(s["q"])}</h3>'
            f'<div style="margin-bottom:12px;">{opts}</div><details style="margin-top:12px;"><summary class="btn secondary" style="display:inline-flex;align-items:center;gap:6px;font-size:12.5px;padding:8px 16px;cursor:pointer;list-style:none;">Show Answer &amp; Explanation ▾</summary>'
            f'<div class="explain show" style="display:block;margin-top:12px;border-left:4px solid var(--accent);"><div class="exlabel" style="color:var(--green);font-weight:800;margin-bottom:8px;">✓ Correct Answer: {s["k"]}. {esc(s["o"][k])}</div>'
            f'<p style="margin:0;line-height:1.65;color:var(--ink);font-size:14.5px;">{esc(s["e"])}</p></div></details></article>')


def quiz_part(s, subject):
    k = 'ABCD'.index(s['k'])
    ans = [{"@type": "Answer", "position": i + 1, "text": o, "encodingFormat": "text/plain"} for i, o in enumerate(s['o'])]
    return {"@type": "Question", "eduQuestionType": "Multiple choice", "text": s['q'], "suggestedAnswer": ans,
            "acceptedAnswer": {"@type": "Answer", "position": k + 1, "text": s['o'][k],
                               "answerExplanation": {"@type": "Comment", "text": s['e']}, "encodingFormat": "text/plain"},
            "name": s['q'], "encodingFormat": "text/plain", "learningResourceType": "Practice problem",
            "educationalAlignment": {"@type": "AlignmentObject", "alignmentType": "educationalSubject", "targetName": subject},
            "typicalAgeRange": "22-"}


def jd(o):
    return json.dumps(o, indent=2, ensure_ascii=False).replace('</', '<\\/')


created = []
for subj in syl:
    sname, sslug = subj['name'], slug(subj['name'])
    mods = [m for m in subj['modules'] if has_page(m)]
    for idx, m in enumerate(mods):
        if m['id'] in existing:
            continue
        name, mslug, sec, n = m['name'], slug(m['name']), m.get('section') or sname, m['questionCount']
        url = f'https://medladder.top/subjects/{sslug}/{mslug}'
        title = f'{name} MCQs | MBBS, NEET PG & FMGE'
        desc = f'{name} MCQs with answers and explanations for MBBS, NEET PG, FMGE & INI-CET {sname} revision.'
        about = (f'{name} MCQs cover the high-yield facts of this {sname} topic ({sec}), written in the style of NEET PG, '
                 f'FMGE and INI-CET questions, with a mix of clinical vignettes and direct recall. Every question has the correct '
                 f'answer and an explanation with a textbook reference.')
        faq2 = (f'MedLadder includes {n} curated MCQs for {name} under {sname} ({sec}), covering MBBS, NEET PG, FMGE, '
                f'INI-CET and NEET SS preparation.')
        ss = samples.get(m['id'], [])
        quiz = {"@context": "https://schema.org", "@type": "Quiz", "name": title, "description": desc,
                "educationalLevel": "Postgraduate Medical Entrance", "assesses": f'{sname} - {name}',
                "about": {"@type": "Thing", "name": name},
                "educationalAlignment": [{"@type": "AlignmentObject", "alignmentType": "educationalSubject", "targetName": sname},
                                         {"@type": "AlignmentObject", "alignmentType": "educationalLevel", "targetName": "Postgraduate Medical Entrance"}],
                "hasPart": [quiz_part(s, sname) for s in ss], "provider": "__PROVIDER__"}
        crumbs = {"@context": "https://schema.org", "@type": "BreadcrumbList", "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": "Home", "item": "https://medladder.top/"},
            {"@type": "ListItem", "position": 2, "name": sname, "item": f'https://medladder.top/subjects/{sslug}'},
            {"@type": "ListItem", "position": 3, "name": name, "item": url}]}
        faq = {"@context": "https://schema.org", "@type": "FAQPage", "mainEntity": [
            {"@type": "Question", "name": f'What do {name} MCQs cover?', "acceptedAnswer": {"@type": "Answer", "text": about}},
            {"@type": "Question", "name": f'How many {name} questions are there, and which exams do they cover?', "acceptedAnswer": {"@type": "Answer", "text": faq2}}]}
        webpage = ('{\n  "@context": "https://schema.org",\n  "@type": "WebPage",\n  "@id": ' + json.dumps(url) + ',\n  "url": ' + json.dumps(url) +
                   ',\n  "reviewedBy": ' + reviewer + ',\n  "name": ' + json.dumps(title, ensure_ascii=False) + ',\n  "description": ' +
                   json.dumps(desc, ensure_ascii=False) + ',\n  "dateModified": "' + TODAY + '"\n}')
        quiz_js = jd(quiz).replace('"__PROVIDER__"', provider)
        same = [x for x in mods if x['id'] != m['id'] and (x.get('section') or sname) == sec]
        other = [x for x in mods if x['id'] != m['id'] and x not in same]
        related = (same + other)[:6]
        rel = ''.join(f'<a href="/subjects/{sslug}/{slug(x["name"])}" class="seo-card" style="display:block;text-decoration:none;"><strong style="font-size:15px;color:var(--ink);">{esc(x["name"])}</strong><br><small style="color:var(--ink-soft);">{fmt(x["questionCount"])} questions</small></a>' for x in related)
        prev_ = mods[idx - 1] if idx > 0 else None
        next_ = mods[idx + 1] if idx + 1 < len(mods) else None
        pn = ''
        if prev_:
            pn += f'<a href="/subjects/{sslug}/{slug(prev_["name"])}" rel="prev" class="btn secondary" style="font-size:14px;padding:10px 18px;text-decoration:none;">← {esc(prev_["name"])}</a>'
        if next_:
            pn += f'<a href="/subjects/{sslug}/{slug(next_["name"])}" rel="next" class="btn secondary" style="font-size:14px;padding:10px 18px;text-decoration:none;">{esc(next_["name"])} →</a>'
        samples_sec = ''
        if ss:
            samples_sec = (f'<section aria-labelledby="seoSamples" style="margin-top:34px;"><h2 id="seoSamples" class="seo-section-title">Sample {esc(name)} MCQs with answers</h2>'
                           + ''.join(sample_html(i + 1, s) for i, s in enumerate(ss)) + '</section>\n      <div class="seo-divider emerald"></div>\n')
        page = f'''<!DOCTYPE html>
<html lang="en" class="dark">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <script src="/theme-init.js"></script>
  <title>{esc(title)}</title>
  <meta name="description" content="{esc(desc)}">
  <meta name="keywords" content="{esc(sname)} MCQs, {esc(sname)} question bank, {esc(sname)} previous year questions, {esc(sname)} high-yield topics, NEET PG question bank, NEET PG MCQs with answers, NEET PG previous year questions, free NEET PG mock test, NEET PG 2027, INI-CET question bank, INI-CET previous year questions, FMGE question bank, best question bank for NEET PG, USMLE question bank, MBBS question bank, NEET SS question bank">
  <meta name="robots" content="index, follow, max-image-preview:large">
  <link rel="canonical" href="{url}">
{skip_css}
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="MedLadder">
  <meta property="og:title" content="{esc(title)}">
  <meta property="og:description" content="{esc(desc)}">
  <meta property="og:url" content="{url}">
  <meta property="og:image" content="https://medladder.top/og-image.png">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="{esc(title)}">
  <meta name="twitter:description" content="{esc(desc)}">
  <meta name="twitter:image" content="https://medladder.top/og-image.png">

{pwa}

  <script type="application/ld+json">
  {jd(crumbs)}
  </script>
  <script type="application/ld+json">{quiz_js}</script>
  <script type="application/ld+json">
  {jd(faq)}
  </script>

{fonts_css}
<script type="application/ld+json">
{webpage}
</script>
</head>

{body_head}
    <main id="main" class="seo-main">
      <nav aria-label="Breadcrumb" class="seo-breadcrumb">
        <a href="/" id="seoHomeTop">← Home</a>
        <span aria-hidden="true">/</span>
        <a href="/subjects/{sslug}" id="seoSubjectCrumb">{esc(sname)}</a>
        <span aria-hidden="true">/</span> <span>{esc(name)}</span>
      </nav>
      <div class="hero-wrap" style="text-align:center;padding:32px 18px 26px;margin-bottom:28px;">
        <div class="hero-eyebrow">Medical Entrance Revision · {esc(sname)}</div>
        <h1 class="title">{esc(name)} <span class="brand-gradient">MCQs</span></h1>
        <p class="subtitle" style="max-width:760px;margin:0 auto 18px;line-height:1.65;">{esc(name)} is part of the {esc(sec)} section of {esc(sname)}. Practise {fmt(n)} exam-style MCQs for MBBS, NEET PG, FMGE, INI-CET and NEET SS, each with the correct answer and a detailed explanation.</p>
        <div class="bento-bar" style="max-width:680px;margin:18px auto 24px;">
          <div class="bento-stat"><div class="bento-stat-num">{fmt(n)}</div><div class="bento-stat-lbl">Questions</div></div>
          <div class="bento-stat"><div class="bento-stat-num">{esc(sec)}</div><div class="bento-stat-lbl">Section</div></div>
        </div>
        <div style="display:flex;flex-wrap:wrap;gap:12px;justify-content:center;margin:22px 0 6px;">
          <button id="seoStartBtn" class="btn" style="font-size:15px;padding:14px 28px;cursor:pointer;">Start {esc(name)} Practice</button>
          <a href="/subjects/{sslug}" class="btn secondary" style="font-size:15px;padding:14px 24px;text-decoration:none;">All {esc(sname)} Topics</a>
        </div>
{reviewed_line}
      </div>
      <div class="seo-divider"></div>
<section aria-labelledby="seoAbout" style="margin-top:30px;"><h2 id="seoAbout" class="seo-section-title">About {esc(name)} MCQs</h2><p style="line-height:1.8;color:var(--ink-soft);font-size:15.5px;">{esc(about)}</p></section>
      <div class="seo-divider emerald"></div>
{samples_sec}<section aria-labelledby="relatedTopics" style="margin-top:36px;">
        <h2 id="relatedTopics" class="seo-section-title">More {esc(sname)} topics</h2>
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:12px;">
          {rel}
        </div>
      </section>

      <div class="seo-divider"></div>
{exam_hubs}
      <div class="seo-divider emerald"></div>
<section aria-labelledby="seoFaq" style="margin-top:38px;">
        <h2 id="seoFaq" class="seo-section-title">Frequently Asked Questions</h2>
        <div style="display:flex;flex-direction:column;gap:6px;">
          <details class="seo-faq-card"><summary>What do {esc(name)} MCQs cover?</summary><p>{esc(about)}</p></details><details class="seo-faq-card"><summary>How many {esc(name)} questions are there, and which exams do they cover?</summary><p>{esc(faq2)}</p></details>
        </div>
      </section>
      <nav aria-label="Previous and next topic" style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-top:32px;">{pn}</nav>
    </main>
{footer}'''
        out = os.path.join(ROOT, 'subjects', sslug, mslug, 'index.html')
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, 'w', encoding='utf-8').write(page)
        created.append(f'/subjects/{sslug}/{mslug}')

    # Subject page: rebuild the topic grid and the ItemList from syllabus order.
    sp = os.path.join(ROOT, 'subjects', sslug, 'index.html')
    h = open(sp, encoding='utf-8').read()
    cards = ''.join(f'<a href="/subjects/{sslug}/{slug(x["name"])}" class="seo-card"><strong>{esc(x["name"])}</strong><small>{fmt(x["questionCount"])} questions · {esc(x.get("section") or sname)}</small></a>' for x in mods)
    h, k1 = re.subn(r'(<section aria-labelledby="subjectTopics".*?gap:12px;">\s*)(.*?)(\s*</div>\s*</section>)', lambda mm: mm.group(1) + cards + mm.group(3), h, count=1, flags=re.S)
    items = [{"@type": "ListItem", "position": i + 1, "name": x['name'], "url": f'https://medladder.top/subjects/{sslug}/{slug(x["name"])}'} for i, x in enumerate(mods)]
    il = json.dumps(items, indent=2, ensure_ascii=False)
    il = '\n'.join(('    ' + ln) if i else ln for i, ln in enumerate(il.split('\n')))
    h, k2 = re.subn(r'"numberOfItems": \d+,\s*"itemListElement": \[.*?\n    \]', lambda mm: f'"numberOfItems": {len(mods)},\n    "itemListElement": ' + il, h, count=1, flags=re.S)
    if not (k1 and k2):
        print('WARN subject page not updated:', sslug, k1, k2)
    open(sp, 'w', encoding='utf-8').write(h)

# sitemap
sm = open(os.path.join(ROOT, 'sitemap.xml'), encoding='utf-8').read()
add = ''.join(f'  <url>\n    <loc>https://medladder.top{p}</loc>\n    <lastmod>{TODAY}</lastmod>\n  </url>\n' for p in created if f'<loc>https://medladder.top{p}</loc>' not in sm)
sm = sm.replace('</urlset>', add + '</urlset>')
open(os.path.join(ROOT, 'sitemap.xml'), 'w', encoding='utf-8').write(sm)
print('created', len(created))
