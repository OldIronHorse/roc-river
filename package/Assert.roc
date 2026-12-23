# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

import cli.Stdout

Assert := {}.{
    equal : Str, a, a -> Try({ case: Str }, _)
        where [ a.is_eq : a, a -> Bool ]
    equal = |case, expected, actual|
        if actual == expected
            Ok({ case: case })
        else {
            Err(AssertionFailed(case, Str.inspect({ expected, actual })))
        }

    suite : Str, ({} => List(Try({ case: Str }, _))) -> ({}, => Try({}, _))
    suite = |name, cases|
        |{}| run!(name, cases)

    summarise! : List({} => Try({}, _)) => Try({}, [Exit(I32)])
    summarise! = |suites| {
        var $failures = 0
        for s in suites
            if s({}).is_err()
                { $failures = $failures + 1 }
            else
                {}
        Err(Exit($failures))
    }

}

run! : Str, ({} => List(Try({ case: Str }, _))) => Try({}, _)
run! = |name, cases| {
    results = cases({})
    failures = results.keep_errs(|r| r)
    _ = Stdout.line!("\nSuite: ${name}")?
    _ = Stdout.line!("Ran ${results.len().to_str()} tests:")?
    _ = Stdout.line!("    ${results.keep_oks(|r| r).len().to_str()} passed")?
    _ = Stdout.line!("    ${failures.len().to_str()} failed\n")?
    _ = failures.for_each!(|r| { _ = Stdout.line!(Str.inspect(r)) })
    if failures.is_empty()
        Ok({})
    else
        Err(Exit(failures.len().to_i32_wrap()))
}
