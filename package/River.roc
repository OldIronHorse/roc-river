# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

River := {}.{
    fold_try! : Stream(a), acc, (acc, a => Try(acc, _)) => Try(acc, _)
    fold_try! = |stream, init, fn| {
        var $acc = init
        for! item in stream {
            $acc = fn($acc, item)?
        }
        Ok($acc)
    }

    fold_try_until! : Stream(a), acc, (acc, a => Try([Break(acc), Continue(acc)],_)) => Try(acc, _)
    fold_try_until! = |stream, init, fn| {
        var $acc = init
        for! item in stream
            match fn($acc, item)? {
                Continue(acc1) => { $acc = acc1 }
                Break(acc1) => return Ok(acc1)
            }
        Ok($acc)
    }

    ## Maps a function onto the items in a pair of Streams
    ##
    ## If b is exhausted before a the last item drawn from a will be lost
    ## So if this matters to you:
    ##  if you know one stream is shorter make it a
    ##  if you know one stream is endless make it b
    map2 : Stream(a), Stream(b), (a, b => c) -> Stream(c)
    map2 = |a, b, fn|
        Stream.custom(
            (a, b),
            Err(Unknown),
            |(sa, sb)|
                match eat_skips!(sa) {
                    One({ item: ia, rest: ra }) =>
                        match eat_skips!(sb) {
                            One({ item: ib, rest: rb }) =>
                                Ok((fn(ia, ib), (ra, rb)))
                            Done => Err(NoMore)
                        }
                    Done => Err(NoMore)
                }
        )

    prepend : Stream(a), List(a) -> Stream(a)
    prepend = |stream, items|
        Stream.custom(
            (stream, items),
            Err(Unknown),
            |(s, its)|
                match its {
                    [item, .. as rest] => Ok((item, (s, rest)))
                    [] => match eat_skips!(s) {
                        One({ item, rest }) => Ok((item, (rest, [])))
                        Done => Err(NoMore)
                    }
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

