const form = document.getElementById('shieldForm');
const apiInput = document.getElementById('apiBase');
const wsInput = document.getElementById('wsId');
const msg = document.getElementById('msg');

function syncValidity() {
  const value = apiInput.value.trim();
  const valid = /^https?:\/\/.+/.test(value);
  apiInput.setCustomValidity(valid ? '' : 'Invalid URL');
  apiInput.setAttribute('aria-invalid', valid ? 'false' : 'true');
  return valid;
}

async function loadSettings() {
  const res = await chrome.storage.local.get(['apiBase', 'workspaceId']);
  apiInput.value = res.apiBase || 'http://localhost:4000';
  wsInput.value = res.workspaceId || '';
}

apiInput.addEventListener('blur', syncValidity);

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  if (!syncValidity()) {
    apiInput.focus();
    msg.dataset.state = 'error';
    msg.textContent = 'Check your Backend API URL and try again.';
    return;
  }

  await chrome.storage.local.set({
    apiBase: apiInput.value.trim(),
    workspaceId: wsInput.value.trim(),
  });
  msg.dataset.state = 'saved';
  msg.textContent = 'Connected! Distracting sites pause during active sprints.';
});

loadSettings();
