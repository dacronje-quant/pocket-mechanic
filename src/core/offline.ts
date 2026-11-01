/**
 * Keeping the whole game for offline play, politely. The service worker only fetches the app shell
 * when it installs; everything else (about a hundred megabytes of painted art and recorded voices)
 * is offered here, a while after the first screen has settled, and only on a connection that is not
 * Data Saver, mobile data or very slow. Whatever the child actually uses is cached as they go, so a
 * game that skips this step still works offline for the places it has visited.
 */
import { backgroundDownloadsOk } from './connection';

const SETTLE_MS = 12000;
const offers: { art: string[]; audio: string[] } = { art: [], audio: [] };
let timer: ReturnType<typeof setTimeout> | undefined;
let waitingForBetterConnection = false;

/** Safe file names only: the worker re-checks them, but nothing odd should even be sent. */
const SAFE = /^[\w./-]+\.(webp|png|mp3)$/;

export function offerForOffline(kind: 'art' | 'audio', files: string[]): void {
  if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return;
  offers[kind] = [...new Set(files)].filter((f) => SAFE.test(f) && !f.includes('..'));
  if (timer) clearTimeout(timer);
  timer = setTimeout(send, SETTLE_MS);
}

function send(): void {
  timer = undefined;
  if (!backgroundDownloadsOk('heavy')) {
    // try again if the child moves onto Wi-Fi while the game is open
    const c = (navigator as Navigator & { connection?: Partial<EventTarget> }).connection;
    if (typeof c?.addEventListener === 'function' && !waitingForBetterConnection) {
      waitingForBetterConnection = true;
      c.addEventListener('change', () => {
        waitingForBetterConnection = false;
        send();
      }, { once: true });
    }
    return;
  }
  void navigator.serviceWorker.ready
    .then((registration) => {
      // pictures first: they are what makes a place work at all; the voices follow
      if (offers.art.length) registration.active?.postMessage({ type: 'CACHE_ART', files: offers.art });
      if (offers.audio.length) registration.active?.postMessage({ type: 'CACHE_AUDIO', files: offers.audio });
    })
    .catch(() => undefined);
}
