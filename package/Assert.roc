Assert := {}.{
    equal : Str, a, a -> Try({ case: Str }, _)
        where [ a.is_eq : a, a -> Bool ]
    equal = |case, expected, actual|
        if actual == expected
            Ok({ case: case })
        else {
            Err(AssertionFailed(case, { expected, actual }))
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
