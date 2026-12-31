#!/usr/bin/env bash
# Run with bash on a Mac with the Swift command line tools and a desktop session.
set -euo pipefail

root="$(cd -- "$(dirname -- "$0")/.." && pwd)"
renderer="$root/skills/replicate-exhibition-board/scripts/render_a3.sh"
work="$(mktemp -d "${TMPDIR:-/tmp}/a3-test.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT
cd "$work"

cat > 'sample board.html' <<'HTML'
<!doctype html>
<meta charset="utf-8">
<style>
body { margin: 0; width: 1000px; height: 1414px; background: #1444aa; color: white }
header { height: 700px; text-align: center; font: 100px/700px sans-serif }
main { height: 714px; background: #e66d1d; text-align: center }
</style>
<header>A3 test</header>
<main><img src="circle.svg" alt="Green circle"></main>
HTML
cat > circle.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="600" height="600">
  <circle cx="300" cy="300" r="180" fill="#3dc077"/>
</svg>
SVG

expect_failure() {
    local expected=$1
    shift
    if bash "$renderer" "$@" > error.log 2>&1; then
        printf 'Expected failure for arguments: %s\n' "$*" >&2
        exit 1
    else
        local result=$?
        if [[ $result != "$expected" ]]; then
            cat error.log >&2
            exit 1
        fi
    fi
}

expect_failure 2
expect_failure 2 'sample board.html' out.png extra
expect_failure 2 missing.html out.png
expect_failure 2 'sample board.html' 'sample board.html'
ln -s 'sample board.html' alias.html
expect_failure 2 'sample board.html' alias.html
test ! -e out.png

bash "$renderer" 'sample board.html' 'sample board.png'
cat > verify.swift <<'SWIFT'
import Foundation
import ImageIO

func check(_ condition: Bool, _ message: String) {
    if !condition { print(message); exit(1) }
}

let url = URL(fileURLWithPath: "sample board.png")
let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)! as NSDictionary
check(image.width == 3508 && image.height == 4961, "Unexpected pixel dimensions")
for key in [kCGImagePropertyDPIWidth, kCGImagePropertyDPIHeight] {
    let dpi = (info[key] as? NSNumber)?.doubleValue ?? 0
    check(abs(dpi - 300) < 0.1, "Unexpected print density: \(dpi)")
}

// Sample the top, bottom, and embedded image to catch blank or flipped output.
func pixel(_ x: Int, _ y: Int, _ rgb: [Int]) {
    let rect = CGRect(x: x, y: y, width: 1, height: 1)
    let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
                            bytesPerRow: 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.draw(image.cropping(to: rect)!, in: CGRect(x: 0, y: 0, width: 1, height: 1))
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    for i in 0..<3 {
        check(abs(Int(data[i]) - rgb[i]) <= 4, "Unexpected color at (\(x), \(y))")
    }
}
pixel(200, 200, [20, 68, 170])
pixel(200, 4700, [230, 109, 29])
pixel(1754, 3508, [61, 192, 119])
SWIFT
/usr/bin/swift -module-cache-path "$work/modules" verify.swift

# A missing image must fail without replacing a previous good export.
cp 'sample board.png' previous.png
mv circle.svg hidden.svg
expect_failure 1 'sample board.html' 'sample board.png'
grep -q 'circle.svg' error.log || { cat error.log >&2; exit 1; }
cmp previous.png 'sample board.png'
printf 'A3 rendering and input checks passed.\n'
