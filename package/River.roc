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

    #zip! map2!
}
