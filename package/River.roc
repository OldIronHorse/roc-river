# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

import Assert

River := {}.{
    fold_try! : Stream(a), acc, (acc, a => Try(acc, _)) => Try(acc, _)
    fold_try! = |stream, acc, fn|
        match stream.next!() {
            One({item, rest}) =>
                rest |> fold_try!(fn(acc, item)?, fn)
            Skip({rest}) =>
                rest |> fold_try!(acc, fn)
            Done =>
                Ok(acc)
        }

    fold_try_until! : Stream(a), acc, (acc, a => Try([Break(acc), Continue(acc)],_)) => Try(acc, _)
    fold_try_until! = |stream, acc, fn|
        match stream.next!() {
            One({item, rest}) =>
                match fn(acc, item) {
                    Ok(Continue(acc1)) => rest |> fold_try_until!(acc1, fn)
                    Ok(Break(acc1)) => Ok(acc1)
                    Err(e) => Err(e)
                }
            Skip({rest}) =>
                rest |> fold_try_until!(acc, fn)
            Done =>
                Ok(acc)
        }

    map2 : Stream(a), Stream(b), (a, b => c) => Stream(c)
    map2 = |a, b, fn|
        Stream.custom(
            (a, b),
            Err(Unknown),
            |(sa, sb)|
                match (eat_skips!(sa), eat_skips!(sb)) {
                    (One({ item: ia, rest: ra }), One({ item: ib, rest: rb })) =>
                        Ok((fn(ia, ib), (ra, rb)))
                    (Done, _) | (_, Done) => Err(NoMore)
                }
        )

}

eat_skips! : Stream(a) => [One({ item: a, rest: Stream(a) }), Done]
eat_skips! = |stream|
    match stream.next!() {
        One(state) => One(state)
        Done => Done
        Skip({rest}) => eat_skips!(rest)
    }

