/* Search results show page names, because the C search handler renders them
 * from filenames (wiki.c:708-750) and has no way to expand a name into the
 * note's text. This fetches each result's wikitext and swaps in a preview.
 *
 * It is the only place the server genuinely cannot do the work for us.
 * Everything else in the theme is markup and CSS.
 *
 * PageHeader.htm is used for every non-editable page, so this file loads
 * everywhere and must no-op unless we are actually on the search results.
 */
(() => {
  if (document.title !== 'Search') return;

  const SYSTEM_PAGES = [
    'WikiHome',
    'WikiHelp',
    'WikiFiles',
    'Create',
    'Index',
    'Changes',
    'Login',
    'Search',
  ];
  const PREVIEW_LEN = 100;

  document.querySelectorAll('#wikidata a[href]').forEach((a) => {
    const name = a.getAttribute('href');
    if (SYSTEM_PAGES.includes(name) || /\.template$/.test(name)) return;

    fetch(`${name}?edit`)
      .then((r) => r.text())
      .then((html) => {
        const m = html.match(
          /<textarea\b[^>]*\bname=['"]wikitext['"][^>]*>([\s\S]*?)<\/textarea>/,
        );
        if (!m) return;

        /* The wikitext arrives HTML-escaped inside the textarea; round-tripping
           it through a detached element's innerHTML is the decode. */
        const decoder = document.createElement('textarea');
        decoder.innerHTML = m[1];

        const text = decoder.value.replace(/\s+/g, ' ').trim();
        a.textContent = !text
          ? '(empty note)'
          : text.length > PREVIEW_LEN
            ? `${text.slice(0, PREVIEW_LEN)}…`
            : text;
      });
  });
})();
