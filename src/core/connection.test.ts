import { describe, expect, it } from 'vitest';
import { backgroundDownloadsOk } from './connection';

describe('background downloads', () => {
  it('are allowed when the browser says nothing about the connection', () => {
    expect(backgroundDownloadsOk('light', undefined)).toBe(true);
    expect(backgroundDownloadsOk('heavy', undefined)).toBe(true);
    expect(backgroundDownloadsOk('heavy', {})).toBe(true);
  });

  it('never happen on Data Saver', () => {
    expect(backgroundDownloadsOk('light', { saveData: true, effectiveType: '4g' })).toBe(false);
    expect(backgroundDownloadsOk('heavy', { saveData: true, type: 'wifi' })).toBe(false);
  });

  it('never happen on a very slow link', () => {
    for (const effectiveType of ['slow-2g', '2g']) {
      expect(backgroundDownloadsOk('light', { effectiveType })).toBe(false);
      expect(backgroundDownloadsOk('heavy', { effectiveType })).toBe(false);
    }
  });

  it('a few pictures may come over 3G or mobile data, but the hundred-megabyte offline copy may not', () => {
    expect(backgroundDownloadsOk('light', { effectiveType: '3g' })).toBe(true);
    expect(backgroundDownloadsOk('heavy', { effectiveType: '3g' })).toBe(false);
    expect(backgroundDownloadsOk('light', { type: 'cellular', effectiveType: '4g' })).toBe(true);
    expect(backgroundDownloadsOk('heavy', { type: 'cellular', effectiveType: '4g' })).toBe(false);
  });

  it('the offline copy is fine on Wi-Fi or a fast unmetered link', () => {
    expect(backgroundDownloadsOk('heavy', { type: 'wifi', effectiveType: '4g' })).toBe(true);
    expect(backgroundDownloadsOk('heavy', { effectiveType: '4g' })).toBe(true);
  });
});
