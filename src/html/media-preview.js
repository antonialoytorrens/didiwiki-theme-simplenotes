/* Thumbnails for image files in listings.
 *
 * The Index and WikiFiles pages list every file as a bare filename link
 * (wiki.c:637 prints "<li><a href='images/foo.png'>foo.png</a></li>"), which
 * tells you nothing about a picture. This appends a thumbnail below each such
 * link, keeping the filename on top.
 *
 * Only the extensions the server actually serves (wiki.c:1066) are considered.
 * .webp and .svg are deliberately absent: this binary does not serve them at
 * all, so thumbnailing them would just produce broken images. Video is absent
 * too - anything under /files/ is sent as application/octet-stream
 * (wiki.c:1072), which browsers will not reliably play.
 */
(() => {
  const IMAGE_RE = /\.(png|jpe?g|gif)$/i;
  const root = document.getElementById('wikidata');
  if (!root) return;

  /* Load a thumbnail only once it is close to the viewport. A folder can hold
     hundreds of images, and fetching them all to show a list nobody scrolled
     to is exactly what "lazy" is meant to avoid. src stays unset until then. */
  const observer =
    'IntersectionObserver' in window
      ? new IntersectionObserver(
          (entries) => {
            entries.forEach((entry) => {
              if (!entry.isIntersecting) return;
              const img = entry.target;
              img.src = img.dataset.src;
              observer.unobserve(img);
            });
          },
          { rootMargin: '200px' },
        )
      : null;

  root.querySelectorAll('a[href]').forEach((a) => {
    if (!IMAGE_RE.test(a.getAttribute('href'))) return;
    /* Skip links that already wrap an image, e.g. wikitext [url image.png]. */
    if (a.querySelector('img')) return;

    const img = document.createElement('img');
    img.className = 'simplenotes-thumb';
    img.alt = '';
    img.loading = 'lazy';
    img.decoding = 'async';
    img.dataset.src = a.getAttribute('href');

    if (observer) observer.observe(img);
    else img.src = img.dataset.src;

    a.insertAdjacentElement('afterend', img);
  });

  /* Images the wiki rendered from wikitext (wikiashtml.c:360) come out as plain
     <img src> with no loading attribute. Best-effort: the browser honours
     loading='lazy' at parse time, so setting it from script can arrive after a
     fetch has already started. It costs one line and helps when it lands. */
  root.querySelectorAll('img:not(.simplenotes-thumb)').forEach((img) => {
    img.loading = 'lazy';
    img.decoding = 'async';
  });
})();
