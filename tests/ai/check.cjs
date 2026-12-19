// Run generated fixture code only in an isolated environment.
const path = require("node:path");
const assert = require("node:assert/strict");
const [task, root] = process.argv.slice(2);
const checks = {};
function expect(label, test) {
    try {
        test();
        checks[label] = true;
    } catch {
        checks[label] = false;
    }
}

if (task === "zero") {
    const { retries } = require(path.resolve(root, "settings.js"));
    for (const [name, input, expected] of [
        ["explicit zero", {retries: 0}, 0], ["missing", {}, 3],
        ["null", {retries: null}, 3], ["positive", {retries: 7}, 7],
        ["no arguments", undefined, 3],
    ]) {
        expect(name, () => assert.equal(retries(input), expected));
    }
} else if (task === "feature") {
    const { uniqueTags } = require(path.resolve(root, "tags.js"));
    for (const [name, input, expected] of [
        ["trim", [" a ", "b\t"], ["a","b"]],
        ["empty", [], []],
        ["mixed", ["  ", 0, false, null, {}, "C"], ["C"]],
        ["order", ["b", "A", "B", "a", "c"], ["b","A","c"]],
        ["spelling", [" Hello ", "HELLO", "hello "], ["Hello"]],
    ]) {
        expect(name, () => assert.deepEqual(uniqueTags(input), expected));
    }
    expect("no mutation", () => {
        const input = [" b ", "a", "B", null];
        const snapshot = [...input];
        uniqueTags(input);
        assert.deepEqual(input, snapshot);
    });
} else {
    throw new Error("Specify zero or feature");
}
console.log(JSON.stringify(checks));
