import {
  Action,
  ActionPanel,
  Alert,
  Color,
  Icon,
  Keyboard,
  List,
  confirmAlert,
  getPreferenceValues,
  open,
  showToast,
  Toast,
} from "@raycast/api";
import { execFile } from "node:child_process";
import {
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  unlinkSync,
  writeFileSync,
} from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";
import { useEffect, useMemo, useState } from "react";

const execFileAsync = promisify(execFile);

type Preferences = {
  aerospacePath: string;
  includeChromeTabs: boolean;
  workspaces: string;
  scratchpadWorkspace: string;
};

type WindowItem = {
  type: "window";
  id: string;
  workspace: string;
  app: string;
  appBundlePath: string;
  title: string;
};

type ChromeTabItem = {
  type: "chrome-tab";
  id: string;
  chromeWindowId: string;
  tabIndex: string;
  app: "Chrome";
  title: string;
  url: string;
  isActive?: boolean;
  stale?: boolean;
  staleAt?: number;
};

type ChromeBookmarkItem = {
  type: "chrome-bookmark";
  id: string;
  app: "Chrome";
  profile: string;
  folderPath: string;
  title: string;
  url: string;
};

type PickerItem = WindowItem | ChromeTabItem | ChromeBookmarkItem;
type ViewMode = "all" | "windows" | "tabs" | "bookmarks";
type ChromeTabsCacheFile = {
  updatedAt: number;
  tabs: ChromeTabItem[];
  ghosts: ChromeTabItem[];
};

function preferences() {
  return getPreferenceValues<Preferences>();
}

function aerospacePath() {
  return preferences().aerospacePath || "/opt/homebrew/bin/aerospace";
}

function workspaceList() {
  return preferences()
    .workspaces.split(",")
    .map((workspace) => workspace.trim())
    .filter(Boolean);
}

function domainFromUrl(url: string) {
  try {
    return new URL(url).hostname.replace(/^www\./, "");
  } catch {
    return "";
  }
}

function faviconForUrl(url: string) {
  const domain = domainFromUrl(url);
  return domain
    ? `https://www.google.com/s2/favicons?domain=${encodeURIComponent(domain)}&sz=64`
    : Icon.Globe;
}

const CHROME_TABS_STALE_TTL_MS = 15000;
const CHROME_TABS_CACHE_DIR = join(
  homedir(),
  "Library",
  "Caches",
  "raycast-aerospace-switcher",
);
const CHROME_TABS_CACHE_FILE = join(CHROME_TABS_CACHE_DIR, "chrome-tabs.json");
const CHROME_USER_DATA_DIR = join(
  homedir(),
  "Library",
  "Application Support",
  "Google",
  "Chrome",
);

let chromeTabsCache: ChromeTabItem[] = [];
let chromeTabsCacheAt = 0;
let chromeTabsGhosts: ChromeTabItem[] = [];
let chromeTabsRefreshPromise: Promise<ChromeTabItem[]> | null = null;

function markdownEscape(value: string) {
  return value
    .replace(/\\/g, "\\\\")
    .replace(/\[/g, "\\[")
    .replace(/\]/g, "\\]")
    .replace(/\(/g, "\\(")
    .replace(/\)/g, "\\)");
}

function markdownLink(item: ChromeTabItem | ChromeBookmarkItem) {
  return `[${markdownEscape(item.title)}](${item.url})`;
}

type ChromeBookmarkNode = {
  type?: string;
  name?: string;
  url?: string;
  children?: ChromeBookmarkNode[];
};

type ChromeBookmarksFile = {
  roots?: Record<string, ChromeBookmarkNode>;
};

const HIDDEN_BOOKMARK_FOLDERS = new Set([
  "bookmarks bar",
  "barra de favoritos",
]);
const TRASH_BOOKMARK_FOLDERS = new Set(["trash", "papelera"]);

function normalizedBookmarkFolderName(folderName: string) {
  return folderName.trim().toLowerCase();
}

function tabIdentity(item: ChromeTabItem) {
  return item.url || `${item.chromeWindowId}:${item.tabIndex}:${item.title}`;
}

function sanitizeChromeTab(item: ChromeTabItem): ChromeTabItem {
  return {
    type: "chrome-tab",
    id: item.id,
    chromeWindowId: item.chromeWindowId,
    tabIndex: item.tabIndex,
    app: "Chrome",
    title: item.title || "Untitled Tab",
    url: item.url || "",
    isActive: Boolean(item.isActive),
    stale: Boolean(item.stale),
    staleAt: item.staleAt,
  };
}

function readChromeTabsCacheFile(): ChromeTabsCacheFile {
  if (!existsSync(CHROME_TABS_CACHE_FILE)) {
    return { updatedAt: 0, tabs: [], ghosts: [] };
  }

  try {
    const parsed = JSON.parse(
      readFileSync(CHROME_TABS_CACHE_FILE, "utf8"),
    ) as Partial<ChromeTabsCacheFile>;

    return {
      updatedAt: typeof parsed.updatedAt === "number" ? parsed.updatedAt : 0,
      tabs: Array.isArray(parsed.tabs)
        ? parsed.tabs.map(sanitizeChromeTab)
        : [],
      ghosts: Array.isArray(parsed.ghosts)
        ? parsed.ghosts.map(sanitizeChromeTab)
        : [],
    };
  } catch {
    return { updatedAt: 0, tabs: [], ghosts: [] };
  }
}

function writeChromeTabsCacheFile(cache: ChromeTabsCacheFile) {
  try {
    mkdirSync(CHROME_TABS_CACHE_DIR, { recursive: true });
    writeFileSync(CHROME_TABS_CACHE_FILE, JSON.stringify(cache), "utf8");
  } catch {
    // Cache is a best-effort speedup; failing to write should not break switching.
  }
}

function loadChromeTabsCache() {
  const cache = readChromeTabsCacheFile();
  chromeTabsCache = cache.tabs;
  chromeTabsCacheAt = cache.updatedAt;
  chromeTabsGhosts = cache.ghosts;
}

function clearChromeTabsCache() {
  chromeTabsCache = [];
  chromeTabsCacheAt = 0;
  chromeTabsGhosts = [];

  try {
    unlinkSync(CHROME_TABS_CACHE_FILE);
  } catch {
    // Missing or locked cache files can be ignored.
  }
}

function chromeProfileDirs() {
  if (!existsSync(CHROME_USER_DATA_DIR)) {
    return [];
  }

  try {
    return readdirSync(CHROME_USER_DATA_DIR, { withFileTypes: true })
      .filter(
        (entry) =>
          entry.isDirectory() &&
          (entry.name === "Default" || entry.name.startsWith("Profile ")),
      )
      .map((entry) => entry.name);
  } catch {
    return [];
  }
}

function collectChromeBookmarks(
  node: ChromeBookmarkNode | undefined,
  profile: string,
  folderParts: string[],
  bookmarks: ChromeBookmarkItem[],
) {
  if (!node) {
    return;
  }

  if (
    node.type === "folder" &&
    node.name &&
    TRASH_BOOKMARK_FOLDERS.has(normalizedBookmarkFolderName(node.name))
  ) {
    return;
  }

  if (node.type === "url" && node.url) {
    const normalizedFolderParts = folderParts.map(normalizedBookmarkFolderName);
    if (
      normalizedFolderParts.some((part) => TRASH_BOOKMARK_FOLDERS.has(part))
    ) {
      return;
    }

    const visibleFolderParts = folderParts.filter(
      (part) =>
        !HIDDEN_BOOKMARK_FOLDERS.has(normalizedBookmarkFolderName(part)),
    );

    bookmarks.push({
      type: "chrome-bookmark",
      id: `bookmark:${profile}:${bookmarks.length}:${node.url}`,
      app: "Chrome",
      profile,
      folderPath: visibleFolderParts.join(" / "),
      title: node.name || node.url,
      url: node.url,
    });
    return;
  }

  const nextFolderParts =
    node.name && node.type === "folder"
      ? [...folderParts, node.name]
      : folderParts;

  for (const child of node.children || []) {
    collectChromeBookmarks(child, profile, nextFolderParts, bookmarks);
  }
}

function listChromeBookmarks() {
  const bookmarks: ChromeBookmarkItem[] = [];
  const seen = new Set<string>();

  for (const profile of chromeProfileDirs()) {
    const bookmarksFile = join(CHROME_USER_DATA_DIR, profile, "Bookmarks");
    if (!existsSync(bookmarksFile)) {
      continue;
    }

    try {
      const parsed = JSON.parse(
        readFileSync(bookmarksFile, "utf8"),
      ) as ChromeBookmarksFile;

      for (const [rootName, root] of Object.entries(parsed.roots || {})) {
        collectChromeBookmarks(
          root,
          profile,
          [root.name || rootName],
          bookmarks,
        );
      }
    } catch {
      continue;
    }
  }

  return bookmarks.filter((bookmark) => {
    const key = `${bookmark.title}\t${bookmark.url}`;
    if (seen.has(key)) {
      return false;
    }
    seen.add(key);
    return true;
  });
}

async function run(command: string, args: string[]) {
  const { stdout } = await execFileAsync(command, args, {
    maxBuffer: 1024 * 1024 * 10,
  });
  return stdout.trimEnd();
}

async function runAppleScript(lines: string[]) {
  const args = lines.flatMap((line) => ["-e", line]);
  return run("/usr/bin/osascript", args);
}

async function listWindows(): Promise<WindowItem[]> {
  const output = await run(aerospacePath(), [
    "list-windows",
    "--all",
    "--format",
    "%{window-id}\t%{workspace}\t%{app-name}\t%{app-bundle-path}\t%{window-title}",
  ]);

  return output
    .split("\n")
    .filter(Boolean)
    .map((line) => {
      const [id, workspace, app, appBundlePath, ...titleParts] =
        line.split("\t");
      return {
        type: "window" as const,
        id,
        workspace,
        app,
        appBundlePath,
        title: titleParts.join("\t") || app,
      };
    });
}

async function listChromeTabs(): Promise<ChromeTabItem[]> {
  if (!preferences().includeChromeTabs) {
    return [];
  }

  const isRunning = await runAppleScript([
    'application "Google Chrome" is running',
  ]).catch(() => "false");
  if (isRunning !== "true") {
    return [];
  }

  const output = await runAppleScript([
    'tell application "Google Chrome"',
    'set out to ""',
    "repeat with w in windows",
    "set wid to id of w as text",
    "set activeIndex to active tab index of w",
    "repeat with i from 1 to count of tabs of w",
    "set t to tab i of w",
    "set out to out & wid & (ASCII character 9) & (i as text) & (ASCII character 9) & ((i is activeIndex) as text) & (ASCII character 9) & (title of t as text) & (ASCII character 9) & (URL of t as text) & linefeed",
    "end repeat",
    "end repeat",
    "return out",
    "end tell",
  ]).catch(() => "");

  return output
    .split("\n")
    .filter(Boolean)
    .map((line) => {
      const [chromeWindowId, tabIndex, isActive, title, ...urlParts] =
        line.split("\t");
      const url = urlParts.join("\t");
      return {
        type: "chrome-tab" as const,
        id: `${chromeWindowId}:${tabIndex}`,
        chromeWindowId,
        tabIndex,
        app: "Chrome" as const,
        title: title || "Untitled Tab",
        url,
        isActive: isActive === "true",
        stale: false,
        staleAt: undefined,
      };
    });
}

function currentChromeTabsSnapshot() {
  loadChromeTabsCache();

  const now = Date.now();
  const ghosts = chromeTabsGhosts.filter((item) =>
    item.staleAt ? now - item.staleAt < CHROME_TABS_STALE_TTL_MS : false,
  );

  return {
    tabs: [...chromeTabsCache, ...ghosts],
    hasCache: chromeTabsCacheAt > 0,
  };
}

function storeChromeTabsSnapshot(liveTabs: ChromeTabItem[]) {
  const now = Date.now();
  const previous = readChromeTabsCacheFile();
  const liveIdentities = new Set(liveTabs.map(tabIdentity));
  const previousCandidates = [...previous.tabs, ...previous.ghosts];
  const seenGhosts = new Set<string>();
  const ghostTabs = previousCandidates
    .filter((item) => !liveIdentities.has(tabIdentity(item)))
    .map((item) => ({
      ...item,
      stale: true,
      staleAt: item.staleAt || now,
    }))
    .filter((item) => {
      const identity = tabIdentity(item);
      if (seenGhosts.has(identity)) {
        return false;
      }
      seenGhosts.add(identity);
      return item.staleAt
        ? now - item.staleAt < CHROME_TABS_STALE_TTL_MS
        : false;
    });

  chromeTabsCache = liveTabs.map((item) => ({ ...item, stale: false }));
  chromeTabsCacheAt = now;
  chromeTabsGhosts = ghostTabs;
  writeChromeTabsCacheFile({
    updatedAt: chromeTabsCacheAt,
    tabs: chromeTabsCache,
    ghosts: chromeTabsGhosts,
  });
}

async function refreshChromeTabsLive() {
  if (chromeTabsRefreshPromise) {
    return chromeTabsRefreshPromise;
  }

  chromeTabsRefreshPromise = listChromeTabs()
    .then((liveTabs) => {
      storeChromeTabsSnapshot(liveTabs);
      return liveTabs;
    })
    .finally(() => {
      chromeTabsRefreshPromise = null;
    });

  return chromeTabsRefreshPromise;
}

async function currentWorkspace() {
  return run(aerospacePath(), ["list-workspaces", "--focused"]).catch(() => "");
}

async function focusItem(item: PickerItem) {
  if (item.type === "window") {
    await run(aerospacePath(), ["focus", "--window-id", item.id]);
    return;
  }

  if (item.type === "chrome-bookmark") {
    await open(item.url, "Google Chrome");
    return;
  }

  if (item.stale) {
    if (!item.url) {
      await showToast({
        style: Toast.Style.Failure,
        title: "Tab is no longer available",
      });
      return;
    }

    await open(item.url, "Google Chrome");
    return;
  }

  await runAppleScript([
    'tell application "Google Chrome"',
    `set targetWindow to first window whose id is ${item.chromeWindowId}`,
    `set active tab index of targetWindow to ${item.tabIndex}`,
    "set index of targetWindow to 1",
    "activate",
    "end tell",
  ]);
}

async function closeItem(item: WindowItem | ChromeTabItem) {
  if (item.type === "window") {
    await run(aerospacePath(), ["close", "--window-id", item.id]);
    return;
  }

  if (item.stale) {
    await showToast({
      style: Toast.Style.Failure,
      title: "Tab is no longer open",
    });
    return;
  }

  await runAppleScript([
    'tell application "Google Chrome"',
    `set targetWindow to first window whose id is ${item.chromeWindowId}`,
    `close tab ${item.tabIndex} of targetWindow`,
    "end tell",
  ]);
}

async function moveWindow(item: WindowItem, workspace: string) {
  await run(aerospacePath(), [
    "move-node-to-workspace",
    "--window-id",
    item.id,
    workspace,
  ]);
}

function itemKey(item: PickerItem) {
  if (item.type === "window") {
    return `window:${item.id}`;
  }

  if (item.type === "chrome-bookmark") {
    return item.id;
  }

  return `chrome-tab:${item.id}`;
}

function itemIcon(item: PickerItem) {
  if (item.type === "chrome-bookmark") {
    return { source: faviconForUrl(item.url) };
  }

  if (item.type === "chrome-tab") {
    return item.stale
      ? { source: Icon.Globe, tintColor: Color.SecondaryText }
      : { source: faviconForUrl(item.url) };
  }

  return item.appBundlePath
    ? { fileIcon: item.appBundlePath }
    : { source: Icon.Window, tintColor: Color.Blue };
}

function chromeTabAccessories(item: ChromeTabItem, isLoading: boolean) {
  if (item.stale) {
    return [
      { text: `tab ${item.tabIndex}` },
      {
        icon: { source: Icon.CircleDisabled, tintColor: Color.SecondaryText },
        tooltip: "Cached tab. Press Enter to reopen it.",
      },
    ];
  }

  if (isLoading) {
    return [
      { text: `tab ${item.tabIndex}` },
      {
        icon: { source: Icon.CircleProgress75, tintColor: Color.Yellow },
        tooltip: "Refreshing Chrome tabs in the background.",
      },
    ];
  }

  return [
    { text: `tab ${item.tabIndex}` },
    {
      icon: {
        source: item.isActive ? Icon.CheckCircle : Icon.Circle,
        tintColor: Color.Green,
      },
      tooltip: item.isActive ? "Active Chrome tab." : "Open Chrome tab.",
    },
  ];
}

export default function Command() {
  const [items, setItems] = useState<PickerItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isLoadingChromeTabs, setIsLoadingChromeTabs] = useState(false);
  const [viewMode, setViewMode] = useState<ViewMode>("all");
  const [isShowingDetail, setIsShowingDetail] = useState(false);
  const [focusedWorkspace, setFocusedWorkspace] = useState("");

  async function refresh() {
    setIsLoading(true);
    try {
      const bookmarks = listChromeBookmarks();
      const [windows, workspace] = await Promise.all([
        listWindows(),
        currentWorkspace(),
      ]);
      setItems([...windows, ...bookmarks]);
      setFocusedWorkspace(workspace);

      if (preferences().includeChromeTabs) {
        const snapshot = currentChromeTabsSnapshot();
        setItems([...windows, ...snapshot.tabs, ...bookmarks]);
        setIsLoadingChromeTabs(!snapshot.hasCache);

        void refreshChromeTabsLive()
          .then(() => {
            const nextSnapshot = currentChromeTabsSnapshot();
            setItems([...windows, ...nextSnapshot.tabs, ...bookmarks]);
          })
          .catch(async (error) => {
            await showToast({
              style: Toast.Style.Failure,
              title: "Failed to load Chrome tabs",
              message: error instanceof Error ? error.message : String(error),
            });
          })
          .finally(() => {
            setIsLoadingChromeTabs(false);
          });
      } else {
        setIsLoadingChromeTabs(false);
      }
    } catch (error) {
      await showToast({
        style: Toast.Style.Failure,
        title: "Failed to load windows",
        message: error instanceof Error ? error.message : String(error),
      });
    } finally {
      setIsLoading(false);
    }
  }

  useEffect(() => {
    void refresh();
  }, []);

  const windows = useMemo(
    () => items.filter((item): item is WindowItem => item.type === "window"),
    [items],
  );
  const chromeTabs = useMemo(
    () =>
      items.filter((item): item is ChromeTabItem => item.type === "chrome-tab"),
    [items],
  );
  const bookmarks = useMemo(
    () =>
      items.filter(
        (item): item is ChromeBookmarkItem => item.type === "chrome-bookmark",
      ),
    [items],
  );
  const currentWorkspaceWindows = useMemo(
    () => windows.filter((item) => item.workspace === focusedWorkspace),
    [focusedWorkspace, windows],
  );
  const otherWindows = useMemo(
    () => windows.filter((item) => item.workspace !== focusedWorkspace),
    [focusedWorkspace, windows],
  );
  const orderedSections = ["current", "other", "tabs", "bookmarks"] as const;
  const showWindows = viewMode === "all" || viewMode === "windows";
  const showChromeTabs = viewMode === "all" || viewMode === "tabs";
  const showBookmarks = viewMode === "all" || viewMode === "bookmarks";
  const placeholder =
    viewMode === "tabs"
      ? "Search Chrome tabs..."
      : viewMode === "bookmarks"
        ? "Search Chrome favorites..."
        : viewMode === "windows"
          ? "Search windows..."
          : "Search windows, tabs, and favorites...";

  return (
    <List
      filtering={{ keepSectionOrder: true }}
      isLoading={isLoading}
      isShowingDetail={isShowingDetail}
      searchBarPlaceholder={placeholder}
    >
      {orderedSections.map((section) => {
        if (section === "tabs") {
          return showChromeTabs ? (
            <ChromeTabsSection
              key="tabs"
              items={chromeTabs}
              isLoading={isLoadingChromeTabs}
              isShowingDetail={isShowingDetail}
              refresh={refresh}
              setIsShowingDetail={setIsShowingDetail}
              setViewMode={setViewMode}
            />
          ) : null;
        }

        if (section === "bookmarks") {
          return showBookmarks ? (
            <ChromeBookmarksSection
              key="bookmarks"
              items={bookmarks}
              isShowingDetail={isShowingDetail}
              refresh={refresh}
              setIsShowingDetail={setIsShowingDetail}
              setViewMode={setViewMode}
            />
          ) : null;
        }

        if (!showWindows) {
          return null;
        }

        if (section === "current") {
          return (
            <WindowsSection
              key="current"
              title={
                focusedWorkspace
                  ? `Current Workspace ${focusedWorkspace}`
                  : "Current Workspace"
              }
              items={currentWorkspaceWindows}
              isShowingDetail={isShowingDetail}
              refresh={refresh}
              setIsShowingDetail={setIsShowingDetail}
              setViewMode={setViewMode}
              focusedWorkspace={focusedWorkspace}
            />
          );
        }

        return (
          <WindowsSection
            key="other"
            title="Other Windows"
            items={otherWindows}
            isShowingDetail={isShowingDetail}
            refresh={refresh}
            setIsShowingDetail={setIsShowingDetail}
            setViewMode={setViewMode}
            focusedWorkspace={focusedWorkspace}
          />
        );
      })}
    </List>
  );
}

function WindowsSection({
  title,
  items,
  isShowingDetail,
  refresh,
  setIsShowingDetail,
  setViewMode,
  focusedWorkspace,
}: {
  title: string;
  items: WindowItem[];
  isShowingDetail: boolean;
  refresh: () => Promise<void>;
  setIsShowingDetail: (isShowingDetail: boolean) => void;
  setViewMode: (viewMode: ViewMode) => void;
  focusedWorkspace: string;
}) {
  return (
    <List.Section title={title} subtitle={`${items.length}`}>
      {items.map((item) => (
        <List.Item
          key={itemKey(item)}
          icon={itemIcon(item)}
          title={item.title}
          subtitle={isShowingDetail ? undefined : item.app}
          accessories={
            isShowingDetail ? undefined : [{ text: `ws ${item.workspace}` }]
          }
          detail={<ItemDetail item={item} />}
          keywords={[item.app, item.workspace]}
          actions={
            <ItemActions
              item={item}
              refresh={refresh}
              setViewMode={setViewMode}
              isShowingDetail={isShowingDetail}
              setIsShowingDetail={setIsShowingDetail}
              focusedWorkspace={focusedWorkspace}
            />
          }
        />
      ))}
    </List.Section>
  );
}

function ChromeTabsSection({
  items,
  isLoading,
  isShowingDetail,
  refresh,
  setIsShowingDetail,
  setViewMode,
}: {
  items: ChromeTabItem[];
  isLoading: boolean;
  isShowingDetail: boolean;
  refresh: () => Promise<void>;
  setIsShowingDetail: (isShowingDetail: boolean) => void;
  setViewMode: (viewMode: ViewMode) => void;
}) {
  return (
    <List.Section
      title="Chrome Tabs"
      subtitle={isLoading ? "Loading..." : `${items.length}`}
    >
      {items.map((item) => (
        <List.Item
          key={itemKey(item)}
          icon={itemIcon(item)}
          title={item.title}
          subtitle={
            isShowingDetail
              ? undefined
              : domainFromUrl(item.url) || "Google Chrome"
          }
          accessories={
            isShowingDetail ? undefined : chromeTabAccessories(item, isLoading)
          }
          detail={<ItemDetail item={item} />}
          keywords={[
            "Chrome",
            item.tabIndex,
            item.url,
            domainFromUrl(item.url),
          ]}
          actions={
            <ItemActions
              item={item}
              refresh={refresh}
              setViewMode={setViewMode}
              isShowingDetail={isShowingDetail}
              setIsShowingDetail={setIsShowingDetail}
              focusedWorkspace=""
            />
          }
        />
      ))}
    </List.Section>
  );
}

function ChromeBookmarksSection({
  items,
  isShowingDetail,
  refresh,
  setIsShowingDetail,
  setViewMode,
}: {
  items: ChromeBookmarkItem[];
  isShowingDetail: boolean;
  refresh: () => Promise<void>;
  setIsShowingDetail: (isShowingDetail: boolean) => void;
  setViewMode: (viewMode: ViewMode) => void;
}) {
  return (
    <List.Section title="Chrome Favorites" subtitle={`${items.length}`}>
      {items.map((item) => (
        <List.Item
          key={itemKey(item)}
          icon={itemIcon(item)}
          title={item.title}
          subtitle={
            isShowingDetail
              ? undefined
              : domainFromUrl(item.url) || item.folderPath || "Google Chrome"
          }
          accessories={
            isShowingDetail
              ? undefined
              : [
                  {
                    icon: {
                      source: Icon.StarCircle,
                      tintColor: Color.Yellow,
                    },
                    tooltip: item.folderPath || "Chrome favorite.",
                  },
                ]
          }
          detail={<ItemDetail item={item} />}
          keywords={[
            "Chrome",
            "favorite",
            "bookmark",
            item.url,
            item.folderPath,
            domainFromUrl(item.url),
          ]}
          actions={
            <ItemActions
              item={item}
              refresh={refresh}
              setViewMode={setViewMode}
              isShowingDetail={isShowingDetail}
              setIsShowingDetail={setIsShowingDetail}
              focusedWorkspace=""
            />
          }
        />
      ))}
    </List.Section>
  );
}

function ItemDetail({ item }: { item: PickerItem }) {
  const markdown =
    item.type === "window"
      ? `# ${item.title}\n\n${item.app}`
      : `# ${item.title}\n\n${item.url ? `[${item.url}](${item.url})` : "No URL"}${item.type === "chrome-tab" && item.stale ? "\n\nCached tab snapshot" : ""}`;

  return (
    <List.Item.Detail
      markdown={markdown}
      metadata={
        <List.Item.Detail.Metadata>
          <List.Item.Detail.Metadata.Label
            title="Type"
            text={
              item.type === "window"
                ? "Window"
                : item.type === "chrome-tab"
                  ? "Chrome Tab"
                  : "Chrome Favorite"
            }
          />
          <List.Item.Detail.Metadata.Label title="Title" text={item.title} />
          {item.type === "window" ? (
            <>
              <List.Item.Detail.Metadata.Label title="App" text={item.app} />
              <List.Item.Detail.Metadata.Label
                title="Workspace"
                text={item.workspace}
              />
              <List.Item.Detail.Metadata.Label
                title="Window ID"
                text={item.id}
              />
              <List.Item.Detail.Metadata.Label
                title="Bundle Path"
                text={item.appBundlePath || "-"}
              />
            </>
          ) : item.type === "chrome-tab" ? (
            <>
              <List.Item.Detail.Metadata.Label
                title="Domain"
                text={domainFromUrl(item.url) || "-"}
              />
              <List.Item.Detail.Metadata.Label
                title="Status"
                text={item.stale ? "Cached / Closed" : "Live"}
              />
              <List.Item.Detail.Metadata.Link
                title="URL"
                target={item.url}
                text={item.url || "-"}
              />
              <List.Item.Detail.Metadata.Label
                title="Chrome Window ID"
                text={item.chromeWindowId}
              />
              <List.Item.Detail.Metadata.Label
                title="Tab Index"
                text={item.tabIndex}
              />
            </>
          ) : item.type === "chrome-bookmark" ? (
            <>
              <List.Item.Detail.Metadata.Label
                title="Domain"
                text={domainFromUrl(item.url) || "-"}
              />
              <List.Item.Detail.Metadata.Label
                title="Folder"
                text={item.folderPath || "-"}
              />
              <List.Item.Detail.Metadata.Label
                title="Profile"
                text={item.profile}
              />
              <List.Item.Detail.Metadata.Link
                title="URL"
                target={item.url}
                text={item.url || "-"}
              />
            </>
          ) : null}
        </List.Item.Detail.Metadata>
      }
    />
  );
}

function ItemActions({
  item,
  refresh,
  setViewMode,
  isShowingDetail,
  setIsShowingDetail,
  focusedWorkspace,
}: {
  item: PickerItem;
  refresh: () => Promise<void>;
  setViewMode: (viewMode: ViewMode) => void;
  isShowingDetail: boolean;
  setIsShowingDetail: (isShowingDetail: boolean) => void;
  focusedWorkspace: string;
}) {
  async function handleFocus() {
    await focusItem(item);
  }

  async function handleClose() {
    if (item.type === "chrome-bookmark") {
      return;
    }

    const confirmed = await confirmAlert({
      title: item.type === "window" ? "Close Window?" : "Close Chrome Tab?",
      message: item.title,
      primaryAction: {
        title: "Close",
        style: Alert.ActionStyle.Destructive,
      },
    });

    if (!confirmed) {
      return;
    }

    await closeItem(item);
    await refresh();
  }

  return (
    <ActionPanel>
      <Action
        title={item.type === "chrome-bookmark" ? "Open Favorite" : "Focus"}
        icon={
          item.type === "chrome-bookmark" ? Icon.StarCircle : Icon.ArrowRight
        }
        onAction={handleFocus}
      />
      <Action
        title="Refresh"
        icon={Icon.ArrowClockwise}
        shortcut={{ modifiers: ["cmd"], key: "r" }}
        onAction={async () => {
          clearChromeTabsCache();
          await refresh();
        }}
      />
      <Action
        title={isShowingDetail ? "Hide Details" : "Show Details"}
        icon={Icon.Sidebar}
        shortcut={{ modifiers: ["cmd"], key: "d" }}
        onAction={() => setIsShowingDetail(!isShowingDetail)}
      />
      <ActionPanel.Section title="View">
        <Action
          title="Show All"
          icon={Icon.List}
          shortcut={{ modifiers: ["cmd"], key: "1" }}
          onAction={() => setViewMode("all")}
        />
        <Action
          title="Show Windows"
          icon={Icon.Window}
          shortcut={{ modifiers: ["cmd"], key: "2" }}
          onAction={() => setViewMode("windows")}
        />
        <Action
          title="Show Chrome Tabs"
          icon={Icon.Globe}
          shortcut={{ modifiers: ["cmd"], key: "t" }}
          onAction={() => setViewMode("tabs")}
        />
        <Action
          title="Show Chrome Favorites"
          icon={Icon.StarCircle}
          shortcut={{ modifiers: ["cmd"], key: "3" }}
          onAction={() => setViewMode("bookmarks")}
        />
      </ActionPanel.Section>
      <ActionPanel.Section title="Window">
        {item.type === "window" ? (
          <MoveToWorkspaceActions
            item={item}
            focusedWorkspace={focusedWorkspace}
            refresh={refresh}
          />
        ) : null}
      </ActionPanel.Section>
      {item.type === "chrome-tab" || item.type === "chrome-bookmark" ? (
        <ActionPanel.Section
          title={item.type === "chrome-tab" ? "Chrome Tab" : "Chrome Favorite"}
        >
          {item.url ? (
            <Action.OpenInBrowser title="Open URL in Browser" url={item.url} />
          ) : null}
          {item.url ? (
            <Action.CopyToClipboard title="Copy URL" content={item.url} />
          ) : null}
          {item.url ? (
            <Action.CopyToClipboard
              title="Copy Markdown Link"
              content={markdownLink(item)}
            />
          ) : null}
        </ActionPanel.Section>
      ) : null}
      <ActionPanel.Section title="Copy">
        <Action.CopyToClipboard title="Copy Title" content={item.title} />
        <Action.CopyToClipboard title="Copy Identifier" content={item.id} />
      </ActionPanel.Section>
      {item.type !== "chrome-bookmark" ? (
        <ActionPanel.Section title="Danger">
          <Action
            title={item.type === "window" ? "Close Window" : "Close Chrome Tab"}
            icon={Icon.XMarkCircle}
            style={Action.Style.Destructive}
            shortcut={{ modifiers: ["cmd"], key: "x" }}
            onAction={handleClose}
          />
        </ActionPanel.Section>
      ) : null}
    </ActionPanel>
  );
}

function MoveToWorkspaceActions({
  item,
  focusedWorkspace,
  refresh,
}: {
  item: WindowItem;
  focusedWorkspace: string;
  refresh: () => Promise<void>;
}) {
  async function handleMove(workspace: string) {
    await moveWindow(item, workspace);
    await refresh();
  }

  return (
    <ActionPanel.Submenu title="Move to Workspace" icon={Icon.ArrowRight}>
      {focusedWorkspace ? (
        <Action
          title={`Current Workspace ${focusedWorkspace}`}
          icon={Icon.Dot}
          onAction={() => void handleMove(focusedWorkspace)}
        />
      ) : null}
      <Action
        title={`Scratchpad ${preferences().scratchpadWorkspace}`}
        icon={Icon.Tray}
        shortcut={{ modifiers: ["cmd", "shift"], key: "z" }}
        onAction={() => void handleMove(preferences().scratchpadWorkspace)}
      />
      {workspaceList().map((workspace) => (
        <Action
          key={workspace}
          title={`Workspace ${workspace}`}
          shortcut={{
            modifiers: ["cmd", "shift"],
            key: (workspace === "10"
              ? "0"
              : workspace) as Keyboard.KeyEquivalent,
          }}
          onAction={() => void handleMove(workspace)}
        />
      ))}
    </ActionPanel.Submenu>
  );
}
