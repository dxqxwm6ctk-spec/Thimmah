# Thimmah support site

Static Arabic-first support and legal pages for Thimmah. Application data is
handled directly by the Flutter app through Supabase Auth, Postgres, and RLS.

## Configure before publishing

Edit `site-config.js` and provide a real HTTPS `siteUrl`, a real public `supportEmail`, and the public `appStoreUrl` after release. Do not publish while values are empty; the site intentionally shows that support contact is not configured.

Replace the sitemap entries with final HTTPS URLs before deployment. Configure the host to serve `404.html` for unknown routes.

## Build and preview

From this directory run `npm run build`, then `npx --yes serve dist`. The output in `dist/` is deployable to Netlify, Cloudflare Pages, GitHub Pages, or any static HTTPS host.

## Deploy on Netlify

1. Push the repository to GitHub or another Git provider.
2. In Netlify, choose **Add new site → Import an existing project** and select the repository.
3. Set **Base directory** to `support-site`.
4. Netlify will read `netlify.toml`; the build command is `npm run build` and the publish directory is `dist`.
5. Deploy the site. Netlify provides HTTPS automatically.
6. After attaching the final Netlify domain, set `siteUrl` in `site-config.js`, run `npm run build`, and redeploy so canonical URLs use the final domain.

The static Netlify site does not need secrets.

Use these public paths in App Store Connect:

- Support: `/`
- Privacy: `/privacy.html`
- Terms: `/terms.html`
- Account deletion: `/deletion.html`

A custom domain can be attached later from Netlify's domain settings. Update `siteUrl` after the domain is final.

Account deletion is available in the authenticated app Settings screen. It
deletes the user's Supabase data through RLS and signs out of Supabase Auth.