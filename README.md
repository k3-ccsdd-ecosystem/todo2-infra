# todo2-infra

製品 todo2 の infra リポジトリ。段階 7（非機能要件）を `claude -p` と対話で進める。雛形 [template-infra](https://github.com/k3-ccsdd-ecosystem/template-infra) から作り、[core](https://github.com/k3-ccsdd-ecosystem/core) の配布物（`.ccsdd/`、`.claude/`、`core.lock`）、構成規約（`CLAUDE.md`）、成果物ディレクトリ、CI、ruleset の定義を持つ。雛形で置いた暫定の決定は template-infra の [`docs/decisions-local.md`](https://github.com/k3-ccsdd-ecosystem/template-infra/blob/main/docs/decisions-local.md)（TI 系）にある。

この README の構成:

1. 段階の進め方
2. ディレクトリとファイル
3. CI と ruleset
4. core への追従
5. ライセンス

段階の進め方と判定は `.ccsdd/docs/` にある（段階ごとの手順は [`how-to/stages/`](./.ccsdd/docs/how-to/stages/)、段階に共通の操作は [`how-to/common.md`](./.ccsdd/docs/how-to/common.md)、段階ごとの小項目と書く範囲は [`reference/process/stages/`](./.ccsdd/docs/reference/process/stages/)、判定の流れと完了条件は [`reference/process/gates.md`](./.ccsdd/docs/reference/process/gates.md)、gate-checker の使い方は [`reference/tools/gate-checker.md`](./.ccsdd/docs/reference/tools/gate-checker.md)、ID は [`reference/process/ids.md`](./.ccsdd/docs/reference/process/ids.md)）。成果物の置き場は [CLAUDE.md](./CLAUDE.md)（構成規約）。

## 1. 段階の進め方

このリポジトリは、雛形 template-infra の README の「製品リポジトリの作り方」で初期化した（段階 7 の小項目 7-1）。7-2 から次のように進める。

1. ローカルの main に切り替えて最新にし、初期化の作業ブランチを消す（`git switch main` → `git pull --ff-only origin main` → `git branch -D init/todo2-infra`）
2. 段階 7 を起動する: `bash .ccsdd/scripts/run-stage.sh 7 7-2 "k3-ccsdd-ecosystem/todo2-fe"`。小項目の順序と引数は [`.ccsdd/docs/how-to/stages/stage-07.md`](./.ccsdd/docs/how-to/stages/stage-07.md) の「手順の表」、起動のしかたは [`.ccsdd/docs/how-to/common.md`](./.ccsdd/docs/how-to/common.md) の「ヘッドレスの起動」

- 1: 作業ブランチは、squash merge だと `git branch -d` では消えない（not fully merged）ため `-D` で消す。リモートの作業ブランチは自動削除で消え、その追跡ブランチは `git fetch --prune` で消える
- 2: `run-stage.sh` は作業ツリーの `.claude/` の設定と skill で起動する

## 2. ディレクトリとファイル

配置の意味は [`.ccsdd/docs/reference/process/common.md`](./.ccsdd/docs/reference/process/common.md) の「パスの書き方」にある製品リポジトリの配置と、`CLAUDE.md` の「層とディレクトリ」にある。この表は変更のしかたを示す。

| パス | 中身 | 変更のしかた |
|---|---|---|
| `docs/07-nfr/` | 段階 7 の成果物 | skill が作る |
| `gates/` | 判定記録と機械チェックの結果 | skill と判定者 |
| `.ccsdd/` | core の配布物、実行記録（`runs/`）、入力の取り出し先（`inputs/`） | 手で変えない |
| `.claude/` | AI 設定 | 手で変えない |
| `core.lock` | 配布元の core のコミットとファイルの hash | 手で変えない |
| `CLAUDE.md` | 構成規約 | 雛形に合わせる |
| `.gitignore`、`.gitattributes` | git の除外と属性 | 雛形に合わせる |
| `.github/workflows/` | CI | 雛形に合わせる |
| `.github/rulesets/` | ruleset の定義 | 雛形に合わせる |

- `.ccsdd/`、`.claude/`、`core.lock` は core から配る。CI が手の変更を検出する（「CI と ruleset」）。直したい点は core へ Issue か PR を出す（D5）
- `.gitignore` で、入力の取り出し先（`.ccsdd/inputs/`）、実行記録（`.ccsdd/runs/`）、Claude Code の個人設定、秘密情報（`.env` 系）をコミットから外す
- 各ディレクトリの `.gitkeep` は、空のディレクトリを git に残すための空ファイル

## 3. CI と ruleset

| 名前 | 種類 | 内容 |
|---|---|---|
| `core-lock` | CI の job（actions の部品 `core-lock` を呼ぶ） | 配布物と `core.lock` の一致 |
| `gate-check` | CI の job（actions の部品 `gate-check` を呼ぶ） | 成果物と判定記録の検査、判定の後の成果物の変更の検査 |
| `stage-issues` | CI の job（actions の部品 `stage-issues` を呼ぶ） | 段階の実装の Issue がすべて閉じている |
| `pr-body` | CI の job（actions の部品 `pr-body` を呼ぶ） | 実装の PR の本文の検査 |
| `close-issues` | CI の job（actions の部品 `close-issues` を呼ぶ） | 既定のブランチ以外へマージした PR の、本文の `Closes #<番号>` の Issue を閉じる |
| `main` | ruleset | 削除・force push の禁止、PR 必須、必須チェック |
| `stage` | ruleset | `stage-*` と `issue-*` の force push の禁止 |

- actions の部品: 部品を呼ぶ job の中の手順は [actions](https://github.com/k3-ccsdd-ecosystem/actions) の部品にあり、`.github/workflows/` が 40 桁のコミット SHA で固定して呼ぶ。workflow には、トリガー、権限、job の名前と条件、リポジトリの checkout だけが残る。部品の入力と版の上げ方は actions の README

PR の種類（[`reference/process/gates.md`](./.ccsdd/docs/reference/process/gates.md) の「PR ごとの検査」）ごとに動く job:

| job | 実装の PR | 判定の PR | その他の PR | main への push |
|---|---|---|---|---|
| `core-lock` | ○ | ○ | ○ | ○ |
| `gate-check` | 判定記録がある段階 | 判定記録がある段階と n | 判定記録がある段階 | 判定記録がある段階 |
| `stage-issues` | — | ○ | — | — |
| `pr-body` | ○ | — | — | — |

- PR の種類: 実装の PR は `issue-<番号>` から、判定の PR は `stage-<n>` から、その他の PR（初期化の `init/<製品>-infra`、core への追従など）はそれ以外のブランチから出る。段階 7 には実装の Issue が無く、実装の PR は出ない
- `core-lock`: `core.lock` の `commit` の core を取得し、その `scripts/sync-core.sh --check --type infra` で、`.ccsdd/` と `.claude/` の配布物（`runs/` と `inputs/` を除く）を `core.lock` と照合する
- `gate-check`: `node .ccsdd/gate-checker/dist/gate-check.mjs --pr-check --base <差分の起点> --branch <PR を出すブランチ> --github --root .` を実行する。main への PR では `--main` を足す。検査する段階（判定記録 `gates/gate-<n>.md` がある段階と、判定の PR ならその段階 n。どちらも無ければ検査しない）、失敗と警告の分け方、判定の後の成果物の変更の検査は gate-checker が決める（[`reference/tools/gate-checker.md`](./.ccsdd/docs/reference/tools/gate-checker.md) の「PR ごとの検査」）。入力記録の固定先は、認証情報なしで `https://github.com/<リポジトリ>.git` から取得する
  - 差分の起点: PR では base の先端（`HEAD^1`。actions/checkout が取り出す `refs/pull/<番号>/merge` の 1 番目の親）、main への push では push の前のコミット。履歴を読むため、checkout は `fetch-depth: 0`
  - 失敗: PR が変えた段階（成果物の置き場か判定記録を変えた段階）と判定の PR の段階 n の不合格。main への PR が、判定記録のある段階の成果物を変え、判定記録を変えていないとき（判定の後の成果物の変更は再判定の PR でだけ main に入る）
  - 警告: PR が変えていない段階の不合格は失敗にせず、「再判定が要る段階」として、PR の注釈と実行の要約（Summary）に出す。警告に出た段階は再判定する（「core への追従」の 6）
- `stage-issues`: ラベル `stage-<n>` の開いている Issue が 0 件であることを確かめる。段階 7 には実装の Issue が無く、0 件で合格になる
- `pr-body`: Issue（`issue-<番号>` の番号）を `gh issue view` で読み、Issue のラベル `stage-<n>` の段階で `gate-check --pr-body --issue` を実行する。workflow `pr-body` にあり、PR の本文を編集したときも動く。段階 8 以降の実装の PR のために置く
- `close-issues`: 実装の PR（`issue-<n>` → `stage-<n>`）のマージで、本文の closing keywords（`Closes #<番号>` など）の Issue を閉じる。GitHub は既定のブランチ以外へのマージでは closing keywords で Issue を閉じない
- 判定の PR（`stage-<n>` → main）は、判定者が判定記録の「人の判定」を書くまで `gate-check` が不合格になる。書いて CI が合格したら、判定者がマージコミットでマージする（GitHub の「Create a merge commit」）。squash と rebase では、判定記録の「対象」のコミットが main の履歴に残らず、以後の `gate-check` が不合格になる（core の L191）
- ruleset `main` の必須チェックは、PR で動く job のすべて（`core-lock`、`gate-check`、`stage-issues`、`pr-body`）。条件に当たらずに動かなかった job（skipped）は、GitHub が合格として扱う。承認の件数は 0（TI4）
- `stage-<n>` と `issue-<n>` はマージ後に GitHub の自動削除（`delete_branch_on_merge`）で消える。ruleset `stage` は削除を禁止しない

## 4. core への追従

core を更新したとき、または雛形の CI が呼ぶ actions の部品の版を上げたとき、作った製品リポジトリごとに行う。雛形を更新しても、既に作った製品リポジトリには届かない。手順と確かめ方は [`.ccsdd/docs/how-to/common.md`](./.ccsdd/docs/how-to/common.md) の「core への追従」、決まりは [`.ccsdd/docs/reference/process/common.md`](./.ccsdd/docs/reference/process/common.md) の「core への追従」にある。この節は、その手順の番号ごとに、infra で使うコマンドと写すファイルを示す。

1. 追従の作業ブランチを作る:

   ```bash
   git fetch origin main
   git switch --no-track -c chore/sync-core origin/main
   ```

2. core のクローンで配布スクリプトを実行する。雛形の種類（infra）は `core.lock` から読むので、`--type` は付けない:

   ```bash
   git switch main
   git pull --ff-only origin main
   scripts/sync-core.sh --target <製品リポジトリのパス> --ref main
   ```

3. 雛形から写すファイルを写す。写すのは、「ディレクトリとファイル」で変更のしかたが「雛形に合わせる」のパスのすべて:

   ```bash
   git fetch https://github.com/k3-ccsdd-ecosystem/template-infra main
   git restore --source=FETCH_HEAD --staged --worktree -- CLAUDE.md .gitignore .gitattributes .github/workflows .github/rulesets
   git status --short   # 雛形と違っていたファイルだけが出る
   ```

4. 配布物を照合してコミットし、PR を作ってマージする。照合は、製品リポジトリで `git add .ccsdd .claude core.lock` を実行してから、core のクローンで行う:

   ```bash
   scripts/sync-core.sh --target <製品リポジトリのパス> --check   # 不一致 0 件
   ```

5. 段階の作業ブランチ `stage-<n>` に main を取り込む:

   ```bash
   git fetch origin
   git switch stage-<n>
   git merge --ff-only origin/stage-<n>   # リモートに stage-<n> があるときだけ。ローカルの stage-<n> をリモートに合わせる
   git merge --no-edit origin/main        # --no-edit: マージコミットのメッセージのエディタを開かない
   git push origin stage-<n>              # リモートに stage-<n> があるときだけ
   ```

6. 作り終えた小項目ごとの機械チェックを行い、再判定する。不合格の小項目は `bash .ccsdd/scripts/run-stage.sh <n> <小項目 ID>` で起動し直す。再判定は、判定の小項目に契機を渡して起動する:

   ```bash
   node .ccsdd/gate-checker/dist/gate-check.mjs --stage <n> --root . --subitem <小項目 ID>
   bash .ccsdd/scripts/run-stage.sh <n> <判定の小項目 ID> "契機: core への追従 <4 の PR の URL>"
   ```

- `core-lock` は `core.lock` の版の sync-core で照合する。`.github/workflows/` は、core を雛形と同じ版以降に配り直してから写す
- 手順が更新されていないかは、template-infra の README の「[core への追従](https://github.com/k3-ccsdd-ecosystem/template-infra#4-core-への追従)」で確かめる

## 5. ライセンス

LICENSE を置かない（全権利保留。D26）。
