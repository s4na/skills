# Model Coverage

実装にある処理のうち、j2l のモデルにないものと、モデルに書いたものの保証で検査していないものを区別します。親の会話を引き継がないサブエージェントが、実装と要件を別々に読み、別のサブエージェントがモデルと照合します。

## 試し方

[インストール手順](../README.md)に従い、サブエージェントを利用できるクライアントを使います。集計には [j2l](https://github.com/s4na/j2l) の coverage 対応版と、例の Ruby コードを解析するための Ruby が必要です。集計できない場合は、未実施の項目と対応表の案を確認できます。

Codex では `$model-coverage`、Claude Code では `/model-coverage` に続けて、次の例を入力します。

> model-coverage/examples/reservation.rb と reserve.j2l を比較して。残席は最初に1以上。予約成立時は残席が0以上で、ちょうど1席減る。承認しないときは cancelled を返す。plan.json は読まずに対応表を作って。

[実装](examples/reservation.rb)の残席を減らす式は[モデル](examples/reserve.j2l)にあります。残席が負にならないことは保証されていますが、2席以上残っているときに残席が減らなくても保証を満たします。承認しない場合はモデルの対象に含まれていません。

## 集計を再現する

このディレクトリで、ビルド済みの j2l のリポジトリを J2L_ROOT に指定します。

```sh
export ELAN_TOOLCHAIN="$(cat "$J2L_ROOT/lean-toolchain")"
"$J2L_ROOT/bin/j2l" check examples/reserve.j2l
"$J2L_ROOT/bin/j2l" inventory --ruby-sites examples/reservation.rb
"$J2L_ROOT/bin/j2l" coverage examples/plan.json --json
```

[対応表の例](examples/plan.json)では3件のうちモデルに2件、保証に1件が対応し、最後のコマンドは終了コード1を返します。対応表にない要件や同じメソッド内の分岐までは集計できません。対象外にする理由や判断がつかない点は記録に残します。

## 参考資料

[j2l の集計方法](https://github.com/s4na/j2l/blob/main/docs/coverage.md) に沿って対応を分類し、[skill-eval](../skill-eval/SKILL.md) の独立した読み取り手順を応用しました。
