import cli.Stdout

Assert := {}.{
    equal : Str, a, a -> Try({ case: Str }, _)
        where [ a.is_eq : a, a -> Bool ]
    equal = |case, expected, actual|
        if actual == expected
            Ok({ case: case })
        else {
            Err(AssertionFailed(case, { expected, actual }))
        }

    report! : List(Try({ case: Str }, _)), Str => Try({}, _)
    report! = |results, suite| {
        failures = results.keep_errs(|r| r)
        _ = Stdout.line!("\nSuite: ${suite}")?
        _ = Stdout.line!("Ran ${results.len().to_str()} tests:")?
        _ = Stdout.line!("    ${results.keep_oks(|r| r).len().to_str()} passed")?
        _ = Stdout.line!("    ${failures.len().to_str()} failed\n")?
        _ = failures.for_each!(|r| { _ = Stdout.line!(Str.inspect(r)) })
        if failures.is_empty()
            Ok({})
        else
            Err(Exit(failures.len().to_i32_wrap()))
    }

    false = |b|
        if b {
            dbg "Expected False"
            False
        } else
            True

    true = |b|
        if b
            True
        else {
            dbg "Expected True"
            False
        }
}
