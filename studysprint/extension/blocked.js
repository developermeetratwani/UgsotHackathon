const params = new URLSearchParams(window.location.search);
const subject = params.get('subject');
const subEl = document.getElementById('sub');

if (subject && subEl) {
  subEl.textContent = `Current sprint: ${subject}`;
  subEl.hidden = false;
}

const backBtn = document.getElementById('backBtn');
if (backBtn) {
  backBtn.addEventListener('click', async () => {
    try {
      const { apiBase } = await chrome.storage.local.get(['apiBase']);
      const target = apiBase && /^https?:\/\//i.test(apiBase) ? apiBase : 'http://localhost:4000';
      window.location.href = target;
    } catch {
      window.location.href = 'http://localhost:4000';
    }
  });
}
