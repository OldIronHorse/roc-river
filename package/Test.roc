# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
    assert: "https://github.com/OldIronHorse/roc-assert/releases/download/0.1.0/58wbaYneD6TU5fCCGhqvDSUey6VTqTNcaY263eHLT3T.tar.zst",
}

import cli.Stdout
import assert.Assert!
import River

main! = |_| {
    Assert!.run_suites!([
        Assert!.suite("River.fold_try!", river_fold_try!),
        Assert!.suite("River.fold_try_until!", river_fold_try_until!),
        Assert!.suite("River.map2", river_map2!),
    ], Stdout.line!)
}

river_fold_try! = |{}| [
    Assert!.equal(
        "success",
        Ok(15),
        [1, 2, 3, 4, 5].iter()
            |> Stream.from_iter()
            |> River.fold_try!(0, |acc, n| Ok(acc + n))
    ),
    Assert!.equal(
        "error in folding function",
        Err(DivByZero),
        [1, 2, 3, 4, 5].iter()
            |> Stream.from_iter()
            |> River.fold_try!(0.I64, |acc, n| acc.div_try(3 - n))
    ),
]

river_fold_try_until! = |{}| [
    Assert!.equal(
        "run to end",
        Ok(15.I64),
        [1, 2, 3, 4, 5].iter()
            |> Stream.from_iter()
            |> River.fold_try_until!(
                0,
                |acc, n|
                    if n > 10
                        Ok(Break(acc))
                    else
                        Ok(Continue(acc + n))
            )
    ),
    Assert!.equal(
        "stop early",
        Ok(10),
        [1, 2, 3, 4, 5, 6, 7, 8].iter()
            |> Stream.from_iter()
            .map(|n| if n > 5 { crash "pulled too far" } else n)
            |> River.fold_try_until!(
                0,
                |acc, n|
                    if n == 5
                        Ok(Break(acc))
                    else
                        Ok(Continue(acc + n))
            )
    ),
    Assert!.equal(
        "error early",
        Err(DivByZero),
        [1, 2, 3, 4, 5].iter()
            |> Stream.from_iter()
            |> River.fold_try_until!(
                0.I64,
                |acc, n|
                    if n > 4
                        Ok(Break(acc))
                    else
                        Ok(Continue(acc.div_try(3 - n)?))
            )
    ),
]

river_map2! = |{}| [
    Assert!.equal(
        "run to end",
        [2, 4, 6, 8, 10],
        {
            a = [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
            b = [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
            a |> River.map2(b, |n1, n2| n1 + n2)
                .collect!()
        }
    ),
    Assert!.equal(
        "first stream shorter",
        [2, 4, 6, 8],
        {
            a = [1, 2, 3, 4].iter()
                |> Stream.from_iter()
            b = [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
            a |> River.map2(b, |n1, n2| n1 + n2)
                .collect!()
        }
    ),
    Assert!.equal(
        "second stream shorter",
        [2, 4, 6, 8],
        {
            a = [1, 2, 3, 4, 5].iter()
                |> Stream.from_iter()
            b = [1, 2, 3, 4].iter()
                |> Stream.from_iter()
            a |> River.map2(b, |n1, n2| n1 + n2)
                .collect!()
        }
    ),
]
