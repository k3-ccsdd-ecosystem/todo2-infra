import http from 'k6/http';
import { check } from 'k6';

// 負荷試験 TST-5（小項目 10-3）。NFR-1（タスク一覧取得の応答時間の上限 1 秒）を SLI-1 で計測する。
// 応答時間の合否は New Relic（計測の NRQL）で判定する。ここでは要求がすべて 200 を返すことを確かめる。
// 稼働環境の URL と実行の ID は環境変数で受け取る（スクリプトに書かない）。
const BE_URL = (__ENV.BE_URL || '').replace(/\/$/, '');
const RUN_ID = __ENV.RUN_ID || '';
// 作るデータの名前に実行ごとのマーカーを含める。setup で作り teardown で消す。
const SCOPE = `ccsdd-test ${RUN_ID} TST-5`;

const TST = 'TST-5';
const JSON_HEADERS = { 'Content-Type': 'application/json' };

export const options = {
  scenarios: {
    load: {
      executor: 'shared-iterations',
      vus: 1,
      iterations: 250,
      maxDuration: '55s',
      gracefulStop: '5s',
    },
  },
  thresholds: {
    // 負荷で送った GET /todos がすべて 200（この TST の check の合格率が 1）
    'checks{tst:TST-5}': ['rate==1'],
    // 稼働環境へ掛ける総リクエスト数の上限（NFR-32 の 300 回）。超えたら中止する
    http_reqs: [{ threshold: 'count<=300', abortOnFail: true }],
  },
};

// setup: マーカー付きタスクを 3 件作り、一覧を空にしない。作った id を VU と teardown に渡す。
// setup の要求にはタグ tst を付けない（この TST の合格率に数えない。POST は件数の NRQL の対象外）。
export function setup() {
  const ids = [];
  for (let i = 1; i <= 3; i += 1) {
    const res = http.post(`${BE_URL}/todos`, JSON.stringify({ todoTitle: `${SCOPE} #${i}` }), {
      headers: JSON_HEADERS,
    });
    if (res.status === 201) ids.push(res.json('todoId'));
  }
  return { ids };
}

// 負荷: タスク一覧取得（API-1, GET /todos）に負荷を掛ける。応答時間は SLI-1（計測の NRQL）で見る。
export default function () {
  const res = http.get(`${BE_URL}/todos`, { tags: { tst: TST } });
  check(res, {
    [`${TST} API-1 タスク一覧取得が 200 を返す`]: (r) => r.status === 200,
  }, { tst: TST });
}

// teardown: setup で作ったタスクだけを削除する（API-4, DELETE /todos/{id}）。
export function teardown(data) {
  const ids = (data && data.ids) || [];
  ids.forEach((id) => {
    if (id !== null && id !== undefined) {
      http.del(`${BE_URL}/todos/${id}`, null, {});
    }
  });
}
