# Login Page Preview Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a login page SVG to `design-previews` that matches the current Flutter login screen and existing preview design system.

**Architecture:** Extend the existing Node SVG generator with one additional screen definition. Reuse its design tokens, icon helper, background, and output loop so the SVG and overview remain deterministic.

**Tech Stack:** Node.js ES modules, SVG, static HTML

---

### Task 1: Add Login Page To The Preview Generator

**Files:**
- Modify: `design-previews/generate-page-previews.mjs`

- [ ] **Step 1: Add a no-navigation phone helper**

Add a `loginPhone(body)` helper beside `phone()` that emits the existing definitions and background without a navigation title or tab bar.

- [ ] **Step 2: Add the login page screen**

Add `15-page-login.svg` to `screens` with:

- Three concentric heart glow circles.
- “情侣专属空间” title and matching subtitle.
- Separate phone and verification-code input cards.
- “获取验证码” action.
- Full-width “登录” primary button.
- Bottom service agreement and privacy policy message.

- [ ] **Step 3: Update overview page count**

Change the generated overview subtitle from 11 pages to 12 pages.

- [ ] **Step 4: Run the generator**

Run:

```bash
node design-previews/generate-page-previews.mjs
```

Expected: exit code 0 and `design-previews/15-page-login.svg` is created.

### Task 2: Update Preview Documentation

**Files:**
- Modify: `design-previews/README.md`

- [ ] **Step 1: Document the new page**

Change the overview count to 12 and add:

```markdown
- `15-page-login.svg`：登录
```

### Task 3: Verify Generated Assets

**Files:**
- Verify: `design-previews/15-page-login.svg`
- Verify: `design-previews/all-pages-overview.html`
- Verify: `design-previews/README.md`

- [ ] **Step 1: Verify generated structure**

Run:

```bash
rg -n "15-page-login|12 个页面|情侣专属空间|获取验证码|登录即代表" design-previews
```

Expected: all new references and login copy are found.

- [ ] **Step 2: Verify SVG shape**

Run:

```bash
node -e "const fs=require('fs');const s=fs.readFileSync('design-previews/15-page-login.svg','utf8');if(!s.includes('width=\"430\" height=\"932\"')||!s.trim().endsWith('</svg>'))process.exit(1)"
```

Expected: exit code 0.

- [ ] **Step 3: Render and inspect**

Render or open `design-previews/15-page-login.svg` and confirm that the page fits the phone frame, all text is visible, and no elements overlap.

## Notes

The project root is not a Git repository, so commit steps are intentionally omitted.
