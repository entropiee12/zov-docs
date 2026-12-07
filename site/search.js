(() => {
  const dialog = document.getElementById('search-dialog');
  const trigger = document.querySelector('.search-trigger');
  const input = document.getElementById('search-input');
  const results = document.getElementById('search-results');
  let pages = [];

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
    .then((index) => { pages = index; })
    .catch(() => { pages = []; });

  input.addEventListener('input', () => {
    const terms = input.value.toLocaleLowerCase().trim().split(/\s+/).filter(Boolean);
    results.replaceChildren();
    if (!terms.length) return;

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
  });
})();
