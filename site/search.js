(() => {
  const dialog = document.getElementById('search-dialog');
  const trigger = document.querySelector('.search-trigger');
  const input = document.getElementById('search-input');
  const results = document.getElementById('search-results');
  const route = location.pathname.endsWith('/') ? location.pathname : `${location.pathname}/`;
  document.querySelectorAll('[data-route]').forEach((link) => {
    if (link.dataset.route === route) link.setAttribute('aria-current', 'page');
  });
  let pages = [];
  let loaded = false;

  const open = () => {
    if (!dialog.open) dialog.showModal();
    input.focus();
  };

  trigger.addEventListener('click', open);
  document.addEventListener('keydown', (event) => {
    if (event.key === '/' && !event.metaKey && !event.ctrlKey && !event.altKey && !['INPUT', 'TEXTAREA'].includes(document.activeElement.tagName)) {
      event.preventDefault();
      open();
    }
  });

  fetch('/search-index.json')
    .then((response) => response.ok ? response.json() : [])
    .then((index) => { pages = index; loaded = true; renderResults(); })
    .catch(() => { pages = []; loaded = true; renderResults(); });

  const renderResults = () => {
    const terms = input.value.toLocaleLowerCase().trim().split(/\s+/).filter(Boolean);
    results.replaceChildren();
    if (!terms.length) return;

    if (!loaded) {
      const item = document.createElement('li');
      item.textContent = 'Loading search index…';
      results.append(item);
      return;
    }

    for (const page of pages) {
      const haystack = `${page.title} ${page.text}`.toLocaleLowerCase();
      if (!terms.every((term) => haystack.includes(term))) continue;
      const item = document.createElement('li');
      const link = document.createElement('a');
      link.href = page.url;
      link.textContent = page.title;
      const summary = document.createElement('small');
      summary.textContent = page.summary;
      link.append(summary);
      item.append(link);
      results.append(item);
    }
    if (!results.children.length) {
      const item = document.createElement('li');
      item.textContent = 'No matching pages.';
      results.append(item);
    }
  };

  input.addEventListener('input', renderResults);
})();
