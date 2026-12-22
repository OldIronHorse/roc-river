# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding
app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import cli.Stdout
import River
import Assert

main! = |_| {
    results = [
        Assert.equal(
            "sum, success",
            Ok(14),
            [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
                |> River.fold_try!(0, |acc, n| Ok(acc + n))
        ),
        Assert.equal(
            "error in folding function",
            Err(DivByZero),
            [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
                |> River.fold_try!(0.I64, |acc, n| acc.div_try(3 - n))
        ),
    ]
    _ = Stdout.line!("Ran ${results.len().to_str()} tests:")?
    _ = Stdout.line!("    ${results.keep_oks(|r| r).len().to_str()} passed")?
    _ = Stdout.line!("    ${results.keep_errs(|r| r).len().to_str()} failed\n")?
    _ = results.keep_errs(|r| r)
        .for_each!(|r| { _ = Stdout.line!(Str.inspect(r)) })
    Ok({})
}

