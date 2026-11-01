/**
 * Is it all right to download things in the background? A family's data allowance and a slow
 * connection both matter more than having every picture ready early, so the answer is cautious.
 * (No Phaser or DOM imports: the policy is a plain function and is unit-tested.)
 */

/** The parts of the Network Information API the game looks at (Chrome/Android; absent elsewhere). */
export interface ConnectionInfo {
  saveData?: boolean;
  effectiveType?: string;
  type?: string;
}

function currentConnection(): ConnectionInfo | undefined {
  try {
    return (navigator as Navigator & { connection?: ConnectionInfo }).connection;
  } catch {
    return undefined;
  }
}

/**
 * May the game download things nobody has asked for yet? `light` is a few megabytes of pictures for
 * scenes the child will reach soon; `heavy` is the complete offline copy (about a hundred). Neither
 * happens on Data Saver or a very slow link, and `heavy` also waits for a connection that is not
 * mobile data or 3G, so a family's data allowance is never spent in the background. When the browser
 * says nothing about the connection, both are allowed.
 */
export function backgroundDownloadsOk(level: 'light' | 'heavy', c: ConnectionInfo | undefined = currentConnection()): boolean {
  if (!c) return true;
  if (c.saveData) return false;
  if (c.effectiveType === 'slow-2g' || c.effectiveType === '2g') return false;
  if (level === 'light') return true;
  return c.type !== 'cellular' && c.effectiveType !== '3g';
}
