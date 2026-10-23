# 開発の作業 (`nim <task>`)。make を使わない。一覧は `nim help` の末尾。
#
#   nim test           tests/external/test_*.nim の全テスト
#   nim specCoverage   G1 の表。標準出力が docs/quality/g1-spec-coverage.md になる
#   nim clean
#
# nimble の task にしないのは、build・test・install が nimble の組み込みのコマンドと重なり、
# 依存の解決も走るため。

import std/[os, strutils, algorithm]

# G1 の道具は nim-typeset にあり、引数はリポジトリのルート
const specCoverageSrc = "../nim-typeset/tests/tools/spec_coverage.nim"

proc testFiles(dir: string): seq[string] =
  ## dir の test_*.nim を名前の順に。新しいテストのファイルは task を直さずに拾われる
  for f in listFiles(dir):
    let name = f.extractFilename
    if name.startsWith("test_") and name.endsWith(".nim"): result.add f
  result.sort()

task test, "all tests":
  mkDir("bin/tests")
  for t in testFiles("tests/external"):
    echo "== " & t
    exec "nim c -r --hints:off -o:bin/tests/" & t.extractFilename.changeFileExt("") & " " & t

# 宣言と食い違う ID があれば非 0 で終わる
task specCoverage, "G1 spec-coverage table":
  mkDir("bin/tools")
  exec "nim c --hints:off -o:bin/tools/spec_coverage " & specCoverageSrc
  exec "./bin/tools/spec_coverage . > docs/quality/g1-spec-coverage.md"

task clean, "remove build outputs":
  for d in ["bin", "nimcache"]:
    rmDir(d)
