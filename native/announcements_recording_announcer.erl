%% Copyright 2026 James Casey
%% SPDX-License-Identifier: Apache-2.0

-module(announcements_recording_announcer).

-moduledoc """
Backing store for `RecordingAnnouncer`, the announcements test double.

A recorder handle has the same tagged-map shape as the core `Announcer`
(`#{'$beamtalk_class', ref}`), so every inherited `Announcer` method
(`when:do:`, `subscriptions`, `unsubscribe:`, ...) works on it unchanged. It
also carries `log`: an anonymous public `ordered_set` ETS table, keyed by a
monotonic integer, holding each recorded event in arrival order.

The table belongs to the process that created the recorder and is deleted
when that process exits, so a recorder made in a test dies with the test.
Any process on the same node may record into it.

`RecordingAnnouncer` is `native:` to this module, so each exported function is
named after the first keyword of the method that delegates to it.
""".

-export([
    new/0,
    announce/2,
    announceAndWait/2,
    announceAndWait/3,
    announcements/1,
    reset/1
]).

-type recorder() :: #{
    '$beamtalk_class' := 'RecordingAnnouncer',
    ref := reference(),
    log := ets:tid()
}.
-export_type([recorder/0]).

-doc "Mint a recorder handle with a fresh, empty log owned by the caller.".
-spec new() -> recorder().
new() ->
    Log = ets:new(announcements_recording_announcer, [ordered_set, public]),
    #{'$beamtalk_class' => 'RecordingAnnouncer', ref => make_ref(), log => Log}.

-doc "Append `Event` to the recorder's log. Never dispatches it.".
-spec announce(recorder(), term()) -> nil.
announce(#{log := Log}, Event) ->
    true = ets:insert(Log, {erlang:unique_integer([monotonic]), Event}),
    nil.

-doc "Append `Event` to the recorder's log. No subscriber runs, so there is no wait.".
-spec announceAndWait(recorder(), term()) -> nil.
announceAndWait(Recorder, Event) ->
    announce(Recorder, Event).

-doc "Append `Event` to the recorder's log. The timeout is ignored.".
-spec announceAndWait(recorder(), term(), term()) -> nil.
announceAndWait(Recorder, Event, _Timeout) ->
    announce(Recorder, Event).

-doc "Every recorded event, oldest first.".
-spec announcements(recorder()) -> [term()].
announcements(#{log := Log}) ->
    [Event || {_Seq, Event} <- ets:tab2list(Log)].

-doc "Forget every recorded event.".
-spec reset(recorder()) -> nil.
reset(#{log := Log}) ->
    true = ets:delete_all_objects(Log),
    nil.
