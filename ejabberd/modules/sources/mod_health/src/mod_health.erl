%%%-------------------------------------------------------------------
%%% @doc
%%% ejabberd healthcheck module
%%% Provides HTTP endpoints for health monitoring
%%% @end
%%%-------------------------------------------------------------------
-module(mod_health).
-author('adem@24saatteis.com').

-behaviour(gen_mod).

%% gen_mod callbacks
-export([start/2, stop/1, reload/3, depends/2, mod_options/1, mod_doc/0]).

%% HTTP handler
-export([process/2]).

-include("logger.hrl").

%%--------------------------------------------------------------------
%% gen_mod callbacks
%%--------------------------------------------------------------------

start(_Host, _Opts) ->
    ?INFO_MSG("Starting healthcheck module", []),
    ok.

stop(_Host) ->
    ?INFO_MSG("Stopping healthcheck module", []),
    ok.

reload(_Host, _NewOpts, _OldOpts) ->
    ok.

depends(_Host, _Opts) ->
    [].

mod_options(_Host) ->
    [].

mod_doc() ->
    #{desc => <<"This module provides HTTP healthcheck endpoints for monitoring.">>}.

%%--------------------------------------------------------------------
%% HTTP handler
%%--------------------------------------------------------------------

process([<<"live">>], _Request) ->
    %% Liveness check - is the server running?
    {200, [{<<"Content-Type">>, <<"application/json">>}],
     <<"{\"status\":\"ok\",\"check\":\"liveness\"}">>};

process([<<"ready">>], _Request) ->
    %% Readiness check - is the server ready to accept connections?
    case check_ready() of
        true ->
            {200, [{<<"Content-Type">>, <<"application/json">>}],
             <<"{\"status\":\"ready\",\"check\":\"readiness\"}">>};
        false ->
            {503, [{<<"Content-Type">>, <<"application/json">>}],
             <<"{\"status\":\"not_ready\",\"check\":\"readiness\"}">>}
    end;

process([], _Request) ->
    %% Basic health check
    Status = get_health_status(),
    case Status of
        healthy ->
            {200, [{<<"Content-Type">>, <<"application/json">>}],
             <<"{\"status\":\"healthy\"}">>};
        unhealthy ->
            {503, [{<<"Content-Type">>, <<"application/json">>}],
             <<"{\"status\":\"unhealthy\"}">>}
    end;

process(_Path, _Request) ->
    {404, [{<<"Content-Type">>, <<"text/plain">>}],
     <<"Not found">>}.

%%--------------------------------------------------------------------
%% Internal functions
%%--------------------------------------------------------------------

check_ready() ->
    %% Check if ejabberd is ready to accept connections
    %% You can add more sophisticated checks here
    try
        case ejabberd_sm:get_vh_session_number(ejabberd_config:get_myname()) of
            N when is_integer(N) -> true;
            _ -> false
        end
    catch
        _:_ -> false
    end.

get_health_status() ->
    %% Perform basic health checks
    %% Check if core processes are running
    try
        %% Check if session manager is alive
        _ = ejabberd_sm:get_vh_session_number(ejabberd_config:get_myname()),
        
        %% Check if router is alive
        case whereis(ejabberd_router) of
            undefined -> unhealthy;
            Pid when is_pid(Pid) -> 
                case is_process_alive(Pid) of
                    true -> healthy;
                    false -> unhealthy
                end
        end
    catch
        _:_ -> unhealthy
    end.