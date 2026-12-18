---
name: netlify-forms
description: Add, fix, or audit Netlify Forms setup for static sites and JavaScript-rendered apps. Use when implementing contact forms, feedback forms, lead capture, file uploads, honeypot or reCAPTCHA spam protection, form notifications, AJAX submissions, or troubleshooting missing Netlify form submissions.
---

# Netlify Forms

Use Netlify Forms when a site deployed on Netlify needs serverless HTML form handling without a custom backend. Prioritize Netlify's build-time form detection rules; most broken setups come from forms that render only in JavaScript, missing `form-name`, mismatched field names, or AJAX posts that bypass Netlify's form handler.

## Core Setup

For a plain static HTML form:

```html
<form name="contact" method="POST" data-netlify="true">
  <label>Name <input type="text" name="name" /></label>
  <label>Email <input type="email" name="email" /></label>
  <label>Message <textarea name="message"></textarea></label>
  <button type="submit">Send</button>
</form>
```

Rules:

- Give every form a unique `name`.
- Add `method="POST"` and `data-netlify="true"` or `netlify`.
- Give every submitted field a `name`.
- Use `action="/thank-you"` for a custom success page, and prefer extensionless paths.
- Confirm form detection is enabled in Netlify and verify the form appears in the site's Forms tab after deploy.

Netlify injects a hidden `form-name` input for detected static HTML forms. Add it yourself in JavaScript-rendered forms and AJAX workflows.

## JavaScript And SSR Apps

For React, Vue, Svelte, Next.js, Remix, Nuxt, TanStack Start, Gatsby, or any client-rendered form, add a static form blueprint that Netlify can parse at build time. Put it somewhere copied to the published output, commonly `public/__forms.html`.

```html
<!doctype html>
<html>
  <body>
    <form name="contact" method="POST" data-netlify="true" netlify-honeypot="bot-field" hidden>
      <input type="hidden" name="form-name" value="contact" />
      <input type="text" name="name" />
      <input type="email" name="email" />
      <textarea name="message"></textarea>
      <input name="bot-field" />
    </form>
  </body>
</html>
```

Then keep the rendered component aligned with the blueprint:

```tsx
<form name="contact" method="POST" data-netlify="true" onSubmit={handleSubmit}>
  <input type="hidden" name="form-name" value="contact" />
  <input type="text" name="name" />
  <input type="email" name="email" />
  <textarea name="message" />
  <input type="text" name="bot-field" hidden />
  <button type="submit">Send</button>
</form>
```

Rules:

- The form `name`, hidden `form-name` value, and submitted `form-name` value must match exactly.
- The static blueprint must include every field name the JavaScript form submits.
- If adding honeypot or reCAPTCHA, include the matching fields/attributes in both the blueprint and submitted form data.
- In SSR apps, prefer posting AJAX submissions to the static blueprint path such as `/__forms.html` so the request reaches Netlify's form handling instead of an SSR catch-all route.

## AJAX Submissions

For ordinary text fields, submit URL-encoded form data:

```ts
async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
  event.preventDefault();
  const form = event.currentTarget;
  const formData = new FormData(form);
  const body = new URLSearchParams();

  formData.forEach((value, key) => {
    if (typeof value === "string") {
      body.append(key, value);
    }
  });

  const response = await fetch("/__forms.html", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: body.toString(),
  });

  if (!response.ok) {
    throw new Error("Form submission failed");
  }
}
```

Rules:

- Submit URL-encoded data, not JSON. In plain JavaScript, `new URLSearchParams(formData).toString()` is fine; in TypeScript, build the `URLSearchParams` body explicitly as shown above.
- Include a hidden `form-name` input or add `form-name` to the request body.
- For static non-SSR sites, posting to `/` is acceptable; for SSR apps, use the static blueprint path.
- Show success and error states in the UI; do not silently swallow failed submissions.

## Spam Protection

Prefer a honeypot for lightweight spam protection:

```html
<form name="contact" method="POST" data-netlify="true" netlify-honeypot="bot-field">
  <p hidden>
    <label>Do not fill this out <input name="bot-field" /></label>
  </p>
  <!-- visible fields -->
</form>
```

For Netlify-provided reCAPTCHA 2, add `data-netlify-recaptcha="true"` to the form and an empty `<div data-netlify-recaptcha="true"></div>` inside the form. Avoid adding custom captcha systems unless the project explicitly needs them.

## File Uploads

Use multipart forms for uploads:

```html
<form name="upload" method="POST" data-netlify="true" enctype="multipart/form-data">
  <input type="hidden" name="form-name" value="upload" />
  <input type="file" name="attachment" />
  <button type="submit">Upload</button>
</form>
```

For AJAX file uploads, send `FormData` directly and do not set a `Content-Type` header; the browser must set the multipart boundary.

## Notifications And API

Configure notifications in Netlify, not in application code, unless the project needs a custom workflow. Netlify supports email, Slack, webhooks, and integrations such as Zapier. For programmatic access, use Netlify's Forms API with a personal access token and avoid exposing the token to client-side code.

## Verification Checklist

- Build output contains a detectable static form for every Netlify form.
- Netlify Forms UI shows the expected form after a deploy.
- Form name, hidden `form-name`, blueprint fields, and submitted fields match.
- AJAX body is URL-encoded for text forms, or raw `FormData` for file uploads.
- SSR apps post to a static blueprint path when route interception is possible.
- Honeypot or reCAPTCHA fields are included and left blank as required.
- A real deploy preview submission appears in verified or spam submissions.
