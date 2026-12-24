# Skills

Codex や Claude Code で使えるスキルを公開しています。

| スキル | できること |
|---|---|
| [dynamic-simulation-test](dynamic-simulation-test/README.md) | 独立した LLM が依存先の応答をその場で生成し、呼び出し元が失敗や再試行をどう扱うかを検証します。 |
| [japanese-writing](japanese-writing/README.md) | 日本語の回答や文書を、誰が何をするかが伝わる表現に直します。必要に応じて textlint で文書を点検できます。 |
| [skill-eval](skill-eval/README.md) | スキルの指示に矛盾がないか点検し、指示の有無で回答がどう変わるかを比較します。必要に応じて Lean 4 で手順を検証できます。 |

## インストール

このリポジトリを取得し、ルートディレクトリで、使っているクライアントに対応するコマンドを実行してください。参照資料やスクリプトも含めてスキル全体をコピーします。同名のスキルがすでにある場合は上書きしません。

```sh
# Codex
mkdir -p "$HOME/.agents/skills"
test -e "$HOME/.agents/skills/japanese-writing" || cp -R japanese-writing "$HOME/.agents/skills/"
test -e "$HOME/.agents/skills/skill-eval" || cp -R skill-eval "$HOME/.agents/skills/"
test -e "$HOME/.agents/skills/dynamic-simulation-test" || cp -R dynamic-simulation-test "$HOME/.agents/skills/"

# Claude Code
mkdir -p "$HOME/.claude/skills"
test -e "$HOME/.claude/skills/japanese-writing" || cp -R japanese-writing "$HOME/.claude/skills/"
test -e "$HOME/.claude/skills/skill-eval" || cp -R skill-eval "$HOME/.claude/skills/"
test -e "$HOME/.claude/skills/dynamic-simulation-test" || cp -R dynamic-simulation-test "$HOME/.claude/skills/"
```

## 試し方

新しいセッションをこのリポジトリのルートで開き、Codex では `$skill-eval`、Claude Code では `/skill-eval` に続けて、次のように依頼してください。

> `skill-eval/examples/notification.md` を静的に点検して。通知が届いた後に応答が途切れたら、どんな問題が起きる？

この[架空の通知手順](skill-eval/examples/notification.md)の点検には、追加のツールは必要ありません。自分の資料を使う場合は、非公開の入力や検証結果をリポジトリに含めないでください。

## ライセンス

このリポジトリのスキル、文書、サンプル、スクリプトは [MIT License](LICENSE) で公開しています。スキルを単体で配布する場合も、同梱の著作権表示と許諾文を残してください。

参考にした資料やスキルの出典と、取り入れた内容は、各スキルの README に記載しています。
