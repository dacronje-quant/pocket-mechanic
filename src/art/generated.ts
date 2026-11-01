/** Painted Copper & Moss illustrations, with procedural art as an offline fallback. */
import Phaser from 'phaser';
import { offerForOffline } from '../core/offline';
import { backgroundDownloadsOk } from '../core/connection';
import { installSeparation } from './separation';

let images: Record<string, string> = {};
let loaded: Promise<void> | null = null;
const generations = new WeakMap<Phaser.Scene, number>();

export function loadArtManifest(): Promise<void> {
  loaded ??= (async () => {
    const controller = new AbortController();
    const timeout = window.setTimeout(() => controller.abort(), 6000);
    try {
      const res = await fetch('./art/manifest.json', { cache: 'no-cache', signal: controller.signal });
      if (res.ok) {
        images = ((await res.json()) as { images?: Record<string, string> }).images ?? {};
        offerForOffline('art', Object.values(images));
      }
    } catch {
      // The complete code-drawn game remains available when images cannot be fetched.
    } finally {
      window.clearTimeout(timeout);
    }
  })();
  return loaded;
}

export const artTextureKey = (id: string): string => `art:${id}`;

function generation(scene: Phaser.Scene): number {
  const value = generations.get(scene) ?? 0;
  if (!generations.has(scene)) generations.set(scene, value);
  return value;
}

/** Bind one activation. Old image callbacks must not populate a restarted scene. */
export function beginArtScene(scene: Phaser.Scene): void {
  installSeparation(scene);
  generations.set(scene, generation(scene) + 1);
  scene.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
    generations.set(scene, generation(scene) + 1);
  });
}

/**
 * Load an illustration without delaying input; stale callbacks are removed on shutdown. `late` is true
 * when the picture had to be fetched after the scene asked (so it should fade in rather than pop in).
 */
export function withArt(scene: Phaser.Scene, id: string, onReady: (key: string, late: boolean) => void): void {
  const expected = generation(scene);
  const live = () => scene.sys.isActive() && generation(scene) === expected;
  void loadArtManifest().then(() => {
    const file = images[id];
    if (!file || !live()) return;
    const key = artTextureKey(id);
    if (scene.textures.exists(key)) {
      onReady(key, false);
      return;
    }
    const event = `filecomplete-image-${key}`;
    const cleanup = () => {
      scene.load.off(event, ready);
      scene.load.off(Phaser.Loader.Events.FILE_LOAD_ERROR, failed);
      scene.events.off(Phaser.Scenes.Events.SHUTDOWN, cleanup);
    };
    const ready = () => {
      cleanup();
      if (live()) onReady(key, true);
    };
    const failed = (failedFile: Phaser.Loader.File) => {
      if (failedFile.key === key) cleanup();
    };
    scene.load.once(event, ready);
    scene.load.on(Phaser.Loader.Events.FILE_LOAD_ERROR, failed);
    scene.events.once(Phaser.Scenes.Events.SHUTDOWN, cleanup);
    // Phaser's loader deduplicates keys that are already queued or inflight.
    scene.load.image(key, `./art/${file}`);
    if (!scene.load.isLoading()) scene.load.start();
  });
}

/**
 * Boot waits only for the title painting, alone, so even a slow connection puts all of its bandwidth
 * into the first thing the player sees. Kip, Nana and the button faces follow straight away, then the
 * pictures the next few scenes use, roughly in the order a new player reaches them.
 */
const FIRST_ART = ['title'];
const NEXT_ART = ['copper-kip-shell', 'kip-modular', 'accessory-feet', 'accessory-keys', 'accessory-toppers', 'ui-surfaces', 'portrait-nana'];
const LATER_ART = ['portrait-cast', 'portrait-creatures', 'item-atlas', 'puzzle-props', 'busy-gadgets', 'portrait-clementine', 'item-musicbox', 'item-atlas-extra', 'tess-modular'];

let warming = false;

/** Fetch these pictures into the browser's cache, `lanes` at a time. Resolves when they are all in (or failed). */
function warmArt(ids: string[], lanes: number, priority: 'high' | 'low'): Promise<void> {
  const urls = ids.map((id) => images[id]).filter((file): file is string => !!file).map((file) => `./art/${file}`);
  let next = 0;
  const worker = async (): Promise<void> => {
    while (next < urls.length) {
      const url = urls[next++];
      try {
        const res = await fetch(url, { priority } as RequestInit);
        await res.blob(); // read it all, so the browser keeps it
      } catch {
        // offline or interrupted: the scene that needs it loads it itself
      }
    }
  };
  return Promise.all(Array.from({ length: lanes }, worker)).then(() => undefined);
}

/**
 * Once the title is up, bring the rest of the painted art into the browser's cache in the background:
 * Kip and the buttons first, then everything else at low priority and two at a time. A scene that needs
 * a picture before it arrives still loads it itself (the browser shares the download), so this only ever
 * makes things appear sooner. The later group is skipped on Data Saver or a slow link.
 */
export function warmRemainingArt(): void {
  if (warming) return;
  warming = true;
  void warmArt(NEXT_ART, 3, 'high').then(() => {
    if (backgroundDownloadsOk('light')) return warmArt(LATER_ART, 2, 'low');
  });
}

/** Wait (briefly) for the title painting; everything else can arrive after the title is up. */
export function preloadCoreArt(scene: Phaser.Scene, budgetMs = 2500): Promise<void> {
  const expected = generation(scene);
  const live = () => scene.sys.isActive() && generation(scene) === expected;
  return new Promise<void>((resolve) => {
    let finished = false;
    const finish = () => {
      if (finished) return;
      finished = true;
      window.clearTimeout(timeout);
      scene.load.off(Phaser.Loader.Events.COMPLETE, finish);
      scene.events.off(Phaser.Scenes.Events.SHUTDOWN, finish);
      warmRemainingArt();
      resolve();
    };
    // This bounds the complete wait, including a slow manifest request.
    const timeout = window.setTimeout(finish, Math.max(0, budgetMs));
    scene.events.once(Phaser.Scenes.Events.SHUTDOWN, finish);
    void loadArtManifest().then(() => {
      if (finished || !live()) return finish();
      const pending = FIRST_ART.filter((id) => images[id] && !scene.textures.exists(artTextureKey(id)));
      if (!pending.length) return finish();
      scene.load.once(Phaser.Loader.Events.COMPLETE, finish);
      for (const id of pending) scene.load.image(artTextureKey(id), `./art/${images[id]}`);
      if (!scene.load.isLoading()) scene.load.start();
    });
  });
}

/**
 * Show something that arrived after the scene was already on screen with a short fade, so a late
 * painting does not pop. Art that was already cached (`late` false) appears at once. `onDone` runs when
 * it is fully visible (use it to hide the code-drawn stand-in underneath).
 */
export function appear<T extends Phaser.GameObjects.GameObject & Phaser.GameObjects.Components.Alpha>(scene: Phaser.Scene, obj: T, late: boolean, ms = 320, onDone?: () => void): T {
  if (!late || !obj.active) {
    onDone?.();
    return obj;
  }
  const target = obj.alpha;
  obj.setAlpha(0);
  scene.tweens.add({
    targets: obj,
    alpha: target,
    duration: ms,
    ease: 'Sine.easeOut',
    onComplete: () => onDone?.(),
  });
  return obj;
}

/** Cover a rectangle, preserving the illustration's proportions. */
export function coverImage(scene: Phaser.Scene, key: string, x: number, y: number, w: number, h: number): Phaser.GameObjects.Image {
  const img = scene.add.image(x + w / 2, y + h / 2, key);
  const scale = Math.max(w / img.width, h / img.height);
  img.setScale(scale);
  const cw = w / scale;
  const ch = h / scale;
  img.setCrop((img.width - cw) / 2, (img.height - ch) / 2, cw, ch);
  return img;
}

/** Fixed-depth backdrop, always below characters and controls. */
export function paintedBackdrop(scene: Phaser.Scene, id: string, depth: number, alpha = 1): void {
  withArt(scene, id, (key, late) => {
    const picture = coverImage(scene, key, 0, 0, scene.scale.width, scene.scale.height)
      .setDepth(depth).setAlpha(alpha).setName(`painted:${id}`);
    appear(scene, picture, late);
  });
}
