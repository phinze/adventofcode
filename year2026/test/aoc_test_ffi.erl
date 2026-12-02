-module(aoc_test_ffi).
-export([args/0, run/1]).

%% Arguments after `gleam test --`, as binaries.
args() ->
    [unicode:characters_to_binary(A) || A <- init:get_plain_arguments()].

%% Run only the named tests, with the same EUnit options and reporter
%% gleeunit uses, then exit like gleeunit does. Each name is a test module
%% ("day02_test") or one function in it ("day02_test.part1_test").
run(Names) ->
    Mods = [spec(N) || N <- Names],
    Opts = [verbose, no_tty,
            {report, {gleeunit_progress, [{colored, true}]}},
            {scale_timeouts, 10}],
    Code = case eunit:test(Mods, Opts) of
        ok -> 0;
        _ -> 1
    end,
    erlang:halt(Code).

spec(Name) ->
    case binary:split(Name, <<".">>) of
        [M, F] -> {binary_to_atom(M, utf8), binary_to_atom(F, utf8)};
        [M] -> binary_to_atom(M, utf8)
    end.
