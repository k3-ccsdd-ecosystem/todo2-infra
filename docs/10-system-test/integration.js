import http from 'k6/http';
import { check } from 'k6';

// 外部結合試験（小項目 10-2）。MVP の US-1〜US-4 を TST-1〜TST-4 で確かめる。
// 稼働環境の URL と実行の ID は環境変数で受け取る（スクリプトに書かない）。
const FE_URL = (__ENV.FE_URL || '').replace(/\/$/, '');
const BE_URL = (__ENV.BE_URL || '').replace(/\/$/, '');
const RUN_ID = __ENV.RUN_ID || '';
// 作るデータの名前に実行ごとのマーカーを含める。シナリオごとに接頭辞を分け、作ったデータに相対で確かめる。
const MARKER = `ccsdd-test ${RUN_ID}`;

const JSON_HEADERS = { 'Content-Type': 'application/json' };

export const options = {
  scenarios: {
    integration: {
      executor: 'per-vu-iterations',
      vus: 1,
      iterations: 1,
    },
  },
  thresholds: {
    'checks{tst:TST-1}': ['rate==1'],
    'checks{tst:TST-2}': ['rate==1'],
    'checks{tst:TST-3}': ['rate==1'],
    'checks{tst:TST-4}': ['rate==1'],
  },
};

function scopeOf(tst) {
  return `${MARKER} ${tst}`;
}

function mineOf(res, scope) {
  const arr = res.json();
  if (!Array.isArray(arr)) return [];
  return arr.filter((t) => t && typeof t.todoTitle === 'string' && t.todoTitle.indexOf(scope) !== -1);
}

function listTodos(tst) {
  return http.get(`${BE_URL}/todos`, { tags: { tst } });
}

function createTask(tst, title) {
  return http.post(`${BE_URL}/todos`, JSON.stringify({ todoTitle: title }), {
    headers: JSON_HEADERS,
    tags: { tst },
  });
}

function deleteTask(tst, id) {
  if (id === null || id === undefined) return;
  http.del(`${BE_URL}/todos/${id}`, null, { tags: { tst } });
}

// FE と BE の結合（FE が BE_URL を読むスクリプトを配信し、BE が FE_URL を CORS で許可する）を確かめる。
function checkIntegration(tst) {
  const fe = http.get(FE_URL, { tags: { tst } });
  const body = String(fe.body || '');
  check(fe, {
    [`${tst} FE_URL が HTML を返す`]: (r) => r.status === 200 && /<html/i.test(body),
  }, { tst });

  // HTML が読むスクリプトを取り出し、BE_URL の文字列があるか確かめる。
  const srcs = [];
  const re = /<script[^>]+src=["']([^"']+)["']/gi;
  let m;
  while ((m = re.exec(body)) !== null) {
    srcs.push(m[1]);
  }
  let scriptHasBeUrl = false;
  for (const src of srcs) {
    const url = /^https?:\/\//i.test(src) ? src : `${FE_URL}/${src.replace(/^\//, '')}`;
    const s = http.get(url, { tags: { tst } });
    if (s.status === 200 && String(s.body || '').indexOf(BE_URL) !== -1) {
      scriptHasBeUrl = true;
      break;
    }
  }
  check(scriptHasBeUrl, {
    [`${tst} FE が読むスクリプトに BE_URL がある`]: (v) => v === true,
  }, { tst });

  // Origin を FE_URL にした BE_URL への要求が、CORS で FE_URL を許可するか確かめる。
  const cors = http.get(`${BE_URL}/todos`, {
    headers: { Origin: FE_URL },
    tags: { tst },
  });
  check(cors, {
    [`${tst} BE が FE_URL を CORS で許可する`]: (r) => {
      const allow = r.headers['Access-Control-Allow-Origin'];
      return allow === FE_URL || allow === '*';
    },
  }, { tst });
}

// TST-1 / US-1-AC1: マーカー付きタスクを 3 件作成し、一覧に作った 3 件が現れる。
function tst1() {
  const tst = 'TST-1';
  const scope = scopeOf(tst);
  checkIntegration(tst);
  const ids = [];
  for (let i = 1; i <= 3; i += 1) {
    const res = createTask(tst, `${scope} #${i}`);
    if (res.status === 201) ids.push(res.json('todoId'));
  }
  check(ids.length, {
    [`${tst} US-1-AC1 のタスクを 3 件作成できた`]: (n) => n === 3,
  }, { tst });
  const list = listTodos(tst);
  const mine = mineOf(list, scope);
  check(list, {
    [`${tst} US-1-AC1 作った 3 件が一覧に現れる`]: (r) => r.status === 200 && mine.length === 3,
  }, { tst });
  ids.forEach((id) => deleteTask(tst, id));
}

// TST-2 / US-2-AC1, US-2-AC2, US-2-AC3: 追加・未完了・空名の検証。
function tst2() {
  const tst = 'TST-2';
  const scope = scopeOf(tst);
  checkIntegration(tst);
  const before = mineOf(listTodos(tst), scope).length;
  const res = createTask(tst, `${scope} #1`);
  check(res, {
    [`${tst} US-2-AC3 追加直後のタスクは 201 で todoCompleted が false`]: (r) =>
      r.status === 201 && r.json('todoCompleted') === false,
  }, { tst });
  const id = res.status === 201 ? res.json('todoId') : null;

  const afterAdd = listTodos(tst);
  const mineAdd = mineOf(afterAdd, scope);
  check(afterAdd, {
    [`${tst} US-2-AC1 追加したタスクが未完了で現れ件数が 1 増える`]: (r) =>
      r.status === 200 &&
      mineAdd.length === before + 1 &&
      mineAdd.some((t) => t.todoTitle === `${scope} #1` && t.todoCompleted === false),
  }, { tst });

  const empty = http.post(`${BE_URL}/todos`, JSON.stringify({ todoTitle: '' }), {
    headers: JSON_HEADERS,
    tags: { tst },
  });
  const afterEmpty = mineOf(listTodos(tst), scope);
  check(empty, {
    [`${tst} US-2-AC2 空のタスク名は 400 で追加されず件数が変わらない`]: (r) =>
      r.status === 400 && afterEmpty.length === before + 1,
  }, { tst });

  deleteTask(tst, id);
}

// TST-3 / US-3-AC1, US-3-AC2: 3 件のうち 1 件だけ完了にする。
function tst3() {
  const tst = 'TST-3';
  const scope = scopeOf(tst);
  checkIntegration(tst);
  const ids = [];
  for (let i = 1; i <= 3; i += 1) {
    const res = createTask(tst, `${scope} #${i}`);
    if (res.status === 201) ids.push(res.json('todoId'));
  }
  check(ids.length, {
    [`${tst} US-3-AC2 のタスクを 3 件作成できた`]: (n) => n === 3,
  }, { tst });
  const target = ids[0];
  const patch = http.patch(`${BE_URL}/todos/${target}`, JSON.stringify({ todoCompleted: true }), {
    headers: JSON_HEADERS,
    tags: { tst },
  });
  check(patch, {
    [`${tst} US-3-AC1 完了にする操作が 200 で todoCompleted が true`]: (r) =>
      r.status === 200 && r.json('todoCompleted') === true,
  }, { tst });
  const list = listTodos(tst);
  const mine = mineOf(list, scope);
  check(list, {
    [`${tst} US-3-AC2 完了にした 1 件だけ完了で残り 2 件は未完了`]: (r) => {
      if (r.status !== 200 || mine.length !== 3) return false;
      const completed = mine.filter((t) => t.todoCompleted === true);
      const notCompleted = mine.filter((t) => t.todoCompleted === false);
      return completed.length === 1 && completed[0].todoId === target && notCompleted.length === 2;
    },
  }, { tst });
  ids.forEach((id) => deleteTask(tst, id));
}

// TST-4 / US-4-AC1, US-4-AC2: 3 件のうち 1 件だけ削除する。
function tst4() {
  const tst = 'TST-4';
  const scope = scopeOf(tst);
  checkIntegration(tst);
  const ids = [];
  for (let i = 1; i <= 3; i += 1) {
    const res = createTask(tst, `${scope} #${i}`);
    if (res.status === 201) ids.push(res.json('todoId'));
  }
  check(ids.length, {
    [`${tst} US-4-AC2 のタスクを 3 件作成できた`]: (n) => n === 3,
  }, { tst });
  const before = mineOf(listTodos(tst), scope).length;
  const target = ids[0];
  const del = http.del(`${BE_URL}/todos/${target}`, null, { tags: { tst } });
  check(del, {
    [`${tst} US-4-AC1 削除操作が 204 を返す`]: (r) => r.status === 204,
  }, { tst });
  const list = listTodos(tst);
  const mine = mineOf(list, scope);
  check(list, {
    [`${tst} US-4-AC1, US-4-AC2 削除した 1 件だけ消えて件数が 1 減り残り 2 件は残る`]: (r) => {
      if (r.status !== 200) return false;
      const stillTarget = mine.some((t) => t.todoId === target);
      return !stillTarget && mine.length === before - 1 && mine.length === 2;
    },
  }, { tst });
  for (let i = 1; i < ids.length; i += 1) deleteTask(tst, ids[i]);
}

export default function () {
  tst1();
  tst2();
  tst3();
  tst4();
}
