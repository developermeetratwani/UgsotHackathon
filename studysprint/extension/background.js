const DEFAULT_DOMAINS = ['instagram.com', 'snapchat.com', 'reddit.com', 'x.com', 'twitter.com'];

async function fetchFocusState() {
  const { apiBase = 'http://localhost:4000', workspaceId = '' } = await chrome.storage.local.get([
    'apiBase',
    'workspaceId',
  ]);
  if (!workspaceId) return { active: false };
  try {
    const res = await fetch(`${apiBase}/api/focus-status`, {
      headers: { 'X-Workspace-Id': workspaceId },
    });
    if (!res.ok) return { active: false };
    return await res.json();
  } catch {
    return { active: false };
  }
}

function extractDomains(rawList) {
  return rawList
    .flatMap((entry) => String(entry).split(/[·,]/))
    .map((token) => token.trim().toLowerCase())
    .filter((token) => token.includes('.') && !token.startsWith('com.'));
}

function isDistractingUrl(url, status) {
  if (!url || !status?.active) return false;
  const lower = url.toLowerCase();
  if (status.blockShorts && (lower.includes('youtube.com/shorts') || lower.includes('instagram.com/reels'))) {
    return true;
  }
  const sourceList = Array.isArray(status.blockedDomains) ? status.blockedDomains : DEFAULT_DOMAINS;
  const domains = extractDomains(sourceList);
  return domains.some((domain) => lower.includes(domain));
}

chrome.tabs.onUpdated.addListener(async (tabId, changeInfo, tab) => {
  const url = changeInfo.url || tab.url;
  if (!url || url.startsWith(chrome.runtime.getURL(''))) return;
  const status = await fetchFocusState();
  if (isDistractingUrl(url, status)) {
    const blockedUrl = chrome.runtime.getURL(
      `blocked.html?subject=${encodeURIComponent(status.subject || 'Study')}`,
    );
    chrome.tabs.update(tabId, { url: blockedUrl });
  }
});
