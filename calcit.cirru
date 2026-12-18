
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |cumulo-reel
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'cumulo-reel.app.client/main!) (:mode :js) (:reload-fn 'cumulo-reel.app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'cumulo-reel.schema/Op
    :server $ {} (:description |) (:init-fn 'cumulo-reel.app.server/main!) (:mode :js) (:reload-fn 'cumulo-reel.app.server/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'cumulo-reel.schema/Op
  :files $ {}
    'cumulo-reel.app.client $ %{} 'FileEntry
      :defs $ {}
        '*mounted? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *mounted? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states ({})
          :examples $ []
          :schema $ quote $ Ref (Map respo.schema/CoordKey respo.schema/StateValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref (Option schema/ClientStore)
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            ws-edn.client/ws-connect-typed!
              str |ws://
                :hostname $ browser/location-snapshot
                , |: $ :port config/site
              ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper protocol/patch-class-mapper
              ws-edn.client/ClientCallbacks :on-open (Some on-ws-open) :on-close (Some on-ws-close) :on-error None :on-data $ Some on-server-data
          :examples $ []
          :schema $ quote $ Fn (-> ws-edn.client/WsClient) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op op-data) (println |Dispatch op op-data)
            match
              try-decode-map-as op $ List Dynamic
              (:ok cursor)
                do
                  reset! *states $ respo.cursor/update-state-map-path @*states cursor $ match op-data
                    (:some data) data
                    (:none) &unit
                  render-if-mounted!
                  , &unit
              (:err _)
                match (try-decode-map-as op Tag)
                  (:ok tag)
                    if (= tag :effect/connect)
                      do (connect!) &unit
                      ws-send! $ match op-data
                        (:some data) ([] tag data)
                        (:none) ([] tag)
                  (:err _)
                    match op
                      (:states cursor s)
                        do
                          reset! *states $ respo.cursor/update-state-map-path @*states
                            decode-map-as cursor $ List Dynamic
                            , s
                          render-if-mounted!
                          , &unit
                      (:effect/connect)
                        do (connect!) &unit
                      _ $ ws-send! op
          :examples $ []
          :schema $ quote $ Fn Dynamic (Option Dynamic) (-> Unit) (:features :io :js-ffi :state)
          :tests $ []
            %{} 'TestEntry (:name |preserves-legacy-list-and-mixed-cursor-keys)
              :code $ quote $ let
                  original @*states
                reset! *states $ {}
                assert= &unit $ dispatch! ([] :panel |member 1) (Some :ready)
                assert=
                  {} $ :panel $ {}
                    |member $ {} $ 1
                      {} $ :data :ready
                  , @*states
                assert= &unit $ dispatch!
                  schema/Op :states ([] :panel |member 2) (respo.schema/state-value :next)
                  , None
                assert=
                  {} $ :panel $ {}
                    |member $ {}
                      1 $ {} $ :data :ready
                      2 $ {} $ :data :next
                  , @*states
                reset! *states original
              :tags $ #{} :state :unit
            %{} 'TestEntry (:name |rejects-invalid-cursor-before-state-mutation)
              :code $ quote $ let
                  original @*states
                  rejected $ try
                    do
                      dispatch! ([] :panel 7) (Some :invalid)
                      , false
                    fn (message)
                      fn-type $ Fn String $ -> Bool
                      , true
                assert= false rejected
                reset! *states original
              :tags $ #{} :state :unit
        'dispatch-op! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-op! (op) (println |Dispatch op)
            match op
              (:states cursor s)
                do
                  reset! *states $ respo.cursor/update-state-map-path @*states cursor s
                  render-if-mounted!
                  , &unit
              (:effect/connect)
                do (connect!) &unit
              _ $ ws-send! op
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            if ssr? $ render-app! realize-ssr!
            render-app! render!
            reset! *mounted? true
            connect!
            browser/add-event-listener! |visibilitychange $ fn (event)
              when
                and (.none? @*store) (page-visible?)
                connect!
              , &unit
            println "|App started!"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            match (protocol/receive-server-patch! *store data)
              (:ok _)
                do (shared/console-log! |Applied-server-patch) (render-if-mounted!)
              (:err detail)
                shared/console-error! $ str |Rejected-server-patch: detail
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :js-ffi :state)
        'on-ws-close $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-ws-close (event) (reset! *store None) (render-if-mounted!) (shared/console-error! "|Lost connection!")
          :examples $ []
          :schema $ quote $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        'on-ws-open $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-ws-open (event) (simulate-login!)
          :examples $ []
          :schema $ quote $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (clear-cache!) (render-app! render!) (println "|Code updated.")
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! (renderer)
            with-memo-frame $ fn () $ renderer mount-target (comp-container @*states @*store)
              fn (op)
                fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                dispatch-op! op
          :examples $ []
          :schema $ quote $ Fn
            Fn respo.dom/DomElement respo.schema/Component
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> Unit
            :features :io :js-ffi :state
        'render-if-mounted! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-if-mounted! ()
            when @*mounted? $ render-app! render!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ List String
                  (:ok pair)
                    if
                      = 2 $ .len pair
                      do (println "|Found storage.")
                        dispatch-op! $ schema/Op :user/log-in
                          .unwrap $ .get pair 0
                          .unwrap $ .get pair 1
                      eprintln "|Invalid stored login pair"
                  (:err error) (eprintln "|Invalid stored login:" error)
              (:none) (println "|Found no storage.")
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'ssr? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def ssr?
            .some? $ browser/query-selector |meta.respo-ssr
          :examples $ []
          :schema $ quote Bool
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.client
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            respo.cursor :refer $ update-state-tree
            cumulo-reel.app.comp.container :refer $ comp-container
            cljs.reader :refer $ read-string
            cumulo-reel.schema :as schema
            cumulo-reel.app.config :as config
            ws-edn.client :refer $ ws-send!
            cumulo-util.activity :refer $ page-visible?
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            cumulo-reel.app.protocol :as protocol
            respo.memo :refer $ with-memo-frame
            respo.schema :as respo.schema
    'cumulo-reel.app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states store)
            match store
              (:none)
                div ({}) (comp-offline)
              (:some store-typed)
                let
                    session store-typed.:session
                    router store-typed.:router
                  div
                    {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                    comp-navigation store-typed.:logged-in? store-typed.:count
                    if store-typed.:logged-in?
                      match router.:name
                        :home $ <> |Home
                        :profile $ div ({})
                          comp-profile (.unwrap store-typed.:user) (cumulo-reel.app.comp.profile/decode-member-names router.:data)
                        _ $ <> $ to-string router.:name
                      div ({})
                        comp-login $ >> states :login
                    comp-status-color store-typed.:color
                    comp-messages
                      filter-map-kv (session.:messages)
                        fn (id message)
                          fn-type $ Fn String schema/Message $ ->
                            MapEntryDecision String $ Map Tag String
                          MapEntryDecision :keep id $ {}
                            :id $ :id message
                            :text $ :text message
                      {}
                      fn (info d!)
                        fn-type $ Fn (Map Tag respo-message.schema/MessageField)
                          Fn schema/Op $ -> Unit
                          -> Unit
                        d! $ schema/Op :session/remove-message $ match (calcit.core/get info :id)
                          (:some value) (decode-map-as value 'String)
                          (:none) (raise "|Missing :id in message info")
                    if config/dev?
                      Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                      , None
                    if config/dev?
                      Some $ comp-reel store-typed.:reel-length $ {}
                      , None
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey respo.schema/StateValue) (Option schema/ClientStore) (-> respo.schema/Component) (:features :io :state)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge-styles ui/global ui/fullscreen ui/column-dispersive
                {} $ :background-color $ :theme config/site
              div $ {} $ :style
                {} $ :height 0
              div $ {} $ :style
                {}
                  :background-image $ str "|url(" (:icon config/site) "|)"
                  :width 128
                  :height 128
                  :background-size :contain
              div
                {}
                  :style $ {} (:cursor :pointer) (:line-height |32px)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    d! $ schema/Op :effect/connect
                <> "|No connection..." $ {} (:font-family ui/font-fancy) (:font-size 24)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} (:class-name css-status-color)
              :style $ let
                  size 24
                {} (:width size) (:height size) (:background-color color)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'css-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-status-color
            {} $ |$0 $ {} (:position :absolute) (:bottom 60) (:left 8) (:border-radius |50%) (:opacity 0.6) (:pointer-events :none)
          :examples $ []
          :schema $ quote String
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.comp.container
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp <> div span >> button
            respo.css :refer $ defstyle
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ =<
            cumulo-reel.app.comp.navigation :refer $ comp-navigation
            cumulo-reel.app.comp.profile :refer $ comp-profile
            cumulo-reel.app.comp.login :refer $ comp-login
            cumulo-reel.comp.reel :refer $ comp-reel
            cumulo-reel.schema :as schema
            cumulo-reel.app.config :as config
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.style :refer $ merge-styles
    'cumulo-reel.app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'LoginState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                cursor $ match (calcit.core/get states :cursor)
                  (:some c)
                    decode-map-as c $ List respo.schema/CoordKey
                  (:none)
                    assert-type ([]) (List respo.schema/CoordKey)
                state $ match (calcit.core/get states :data)
                  (:some value)
                    match (try-struct->map value)
                      (:some as-map)
                        match (try-decode-map-as as-map 'cumulo-reel.app.comp.login/LoginState)
                          (:ok decoded) decoded
                          (:err _) initial-state
                      (:none)
                        match (try-decode-map-as value 'cumulo-reel.app.comp.login/LoginState)
                          (:ok decoded) decoded
                          (:err _) initial-state
                  (:none) initial-state
              div
                {} $ :style $ style/merge-styles ui/flex ui/center
                div ({})
                  div
                    {} $ :style $ {}
                    div ({})
                      input $ {} (:placeholder |Username)
                        :value $ :username state
                        :style ui/input
                        :on-input $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          d! $ schema/Op :states cursor $ respo.schema/state-value
                            struct-with state $ :username $ event-value e
                    space-y 8
                    div ({})
                      input $ {} (:placeholder |Password)
                        :value $ :password state
                        :style ui/input
                        :on-input $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          d! $ schema/Op :states cursor $ respo.schema/state-value
                            struct-with state $ :password $ event-value e
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up")
                      :style $ style/merge-styles style/link
                      :on-click $ on-submit (:username state) (:password state) true
                    space-x 8
                    span $ {} (:inner-text "|Log in")
                      :style $ style/merge-styles style/link
                      :on-click $ on-submit (:username state) (:password state) false
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'event-value $ %{} 'CodeEntry
          :doc "|Read a checked string from a Respo event or the legacy Tag-keyed event Map."
          :code $ quote $ defn event-value (event)
            match (try-struct->map event)
              (:some _m)
                struct-match event
                  respo.schema/RespoEvent checked $ decode-map-as checked.:value $ quote String
                  _ _ $ raise "|Expected RespoEvent or a Tag-keyed event Map"
              (:none)
                let
                    fields $ decode-map-as event $ Map Tag Dynamic
                  match (calcit.core/get fields :value)
                    (:some value)
                      decode-map-as value $ quote String
                    (:none) (raise "|Expected :value string in event Map")
          :examples $ []
          :schema $ quote $ Fn Input (-> String) (:generics Input) (:open :decode)
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state (LoginState :username | :password |)
          :examples $ []
          :schema $ quote LoginState
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (e dispatch!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn schema/Op (-> Unit) (:features :io :state)
                -> Unit
              dispatch! $ if signup? (schema/Op :user/sign-up username password) (schema/Op :user/log-in username password)
              browser/storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            cumulo-reel.schema :as schema
            cumulo-reel.style :as style
            cumulo-reel.app.config :as config
            js-ffi.browser :as browser
    'cumulo-reel.app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? count-members)
            div
              {} $ :class-name $ str-spaced css/row-center css-nav
              div
                {}
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn cumulo-reel.schema/Op $ -> Unit
                      -> Unit
                    d! $ cumulo-reel.schema/Op :router/change :home
                  :style $ {} $ :cursor :pointer
                <> $ :title config/site
              div
                {}
                  :style $ {} $ :cursor |pointer
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn cumulo-reel.schema/Op $ -> Unit
                      -> Unit
                    d! $ cumulo-reel.schema/Op :router/change :profile
                <> $ if logged-in? |Me |Guest
                space-x 8
                <> $ str count-members
          :examples $ []
          :schema $ quote $ Fn Bool Number (-> respo.schema/Component)
        'css-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav
            {} $ |$0 $ {} (:height 48) (:justify-content :space-between) (:padding "|0 16px") (:font-size 16)
              :border-bottom $ str "|1px solid " $ hsl 0 0 0 0.1
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.comp.navigation
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> span div
            respo.css :refer $ defstyle
            cumulo-reel.app.config :as config
    'cumulo-reel.app.comp.profile $ %{} 'FileEntry
      :defs $ {}
        'comp-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} (:class-name css/flex)
                :style $ {} $ :padding 16
              div
                {} (:class-name css/font-fancy)
                  :style $ {} (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ :name user
              space-y 16
              div
                {} $ :class-name css/row
                <> |Members:
                space-x 8
                list->
                  {} $ :class-name css/row
                  map (map-entries members)
                    fn (entry)
                      [] (:key entry)
                        div
                          {} $ :class-name css-member-label
                          <> $ member-display-name $ :value entry
              space-y 48
              div ({})
                button
                  {} (:class-name css/button)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      browser/location-replace! $ str
                        :origin $ browser/location-snapshot
                        , |?time= $ shared/now-ms
                      , &unit
                  <> |Refresh
                space-x 8
                button
                  {} (:class-name css/button)
                    :style $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (e dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      dispatch! $ schema/Op :user/log-out
                      browser/storage-remove! $ :storage-key config/site
                      , &unit
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn schema/ClientUser
            Map Number $ Option String
            -> respo.schema/Component
        'css-member-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-member-label
            {} $ |$0 $ {} (:padding "|0 8px")
              :border $ str "|1px solid " $ hsl 0 0 80
              :border-radius |16px
              :margin "|0 4px"
          :examples $ []
          :schema $ quote String
        'decode-member-names $ %{} 'CodeEntry
          :doc "|Validate legacy member wire keys and nil/String names before typed display; reject malformed names without dropping guest entries."
          :code $ quote $ defn decode-member-names (value)
            filter-map-kv
              decode-map-as value $ Map Number Dynamic
              fn (key name)
                fn-type $ Fn Number Dynamic
                  -> $ MapEntryDecision Number $ Option String
                  :open :decode
                match (cumulo-reel.app.protocol/decode-optional-string name)
                  (:err detail)
                    raise $ str |Invalid-member-name-at- key |: detail
                  (:ok decoded) (MapEntryDecision :keep key decoded)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Number $ Option String
            :generics Input
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |preserves-guest-and-named-keys)
              :code $ quote $ let
                  wire-nil $ cumulo-reel.app.protocol/encode-optional-string None
                assert=
                  {} (7 None)
                    9 $ Some |Ada
                  decode-member-names $ {} (7 wire-nil) (9 |Ada)
            %{} 'TestEntry (:name |rejects-number-name)
              :code $ quote $ assert= true
                try
                  do
                    decode-member-names $ {} $ 7 12
                    , false
                  fn (message)
                    fn-type $ Fn String $ -> Bool
                    .includes? message |Invalid-member-name-at-7
            %{} 'TestEntry (:name |rejects-string-key)
              :code $ quote $ let
                  wire-nil $ cumulo-reel.app.protocol/encode-optional-string None
                assert= true $ try
                  do
                    decode-member-names $ {} $ |7 wire-nil
                    , false
                  fn (message)
                    fn-type $ Fn String $ -> Bool
                    .includes? message "|expected number"
        'member-display-name $ %{} 'CodeEntry
          :doc "|Display missing member names as guests while preserving present strings and session keys."
          :code $ quote $ defn member-display-name (username)
            match username
              (:none) "|访客"
              (:some name) name
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> String)
          :tests $ []
            %{} 'TestEntry (:name |nil-is-guest)
              :code $ quote $ assert= "|访客" (member-display-name None)
            %{} 'TestEntry (:name |present-name-preserved)
              :code $ quote $ assert= |Ada
                member-display-name $ Some |Ada
            %{} 'TestEntry (:name |empty-name-preserved)
              :code $ quote $ assert= |
                member-display-name $ Some |
            %{} 'TestEntry (:name |number-key-and-guest-preserved)
              :code $ quote $ let
                  wire-nil $ cumulo-reel.app.protocol/encode-optional-string None
                match
                  first $ map-entries $ decode-member-names
                    {} $ 7 wire-nil
                  (:none) (raise |Expected-member-entry)
                  (:some entry)
                    do
                      assert= 7 $ :key entry
                      assert= "|访客" $ member-display-name $ :value entry
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.comp.profile
          :require
            respo.util.format :refer $ hsl
            respo.css :refer $ defstyle
            cumulo-reel.schema :as schema
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp list-> <> span div button
            respo.comp.space :refer $ space-x space-y
            cumulo-reel.app.config :as config
            js-ffi.browser :as browser
            js-ffi.shared :as shared
    'cumulo-reel.app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            cumulo-reel.schema/SiteConfig :port 5021 :title |Cumulo :icon |http://cdn.tiye.me/logo/cumulo.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/cumulo-reel/ :theme |#eeeeff :storage-key |reel-storage :storage-file |storage.cirru
          :examples $ []
          :schema $ quote SiteConfig
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.config
          :require
            cumulo-reel.schema :refer $ SiteConfig
            cumulo-util.core :refer $ get-env!
    'cumulo-reel.app.protocol $ %{} 'FileEntry
      :defs $ {}
        'apply-server-patch $ %{} 'CodeEntry (:doc "|验证消息与 change-op，应用 patch 后验证完整结果；失败不发布状态。")
          :code $ quote $ defn apply-server-patch (store data)
            match data
              (:list items)
                if
                  = 2 $ .len items
                  match
                    .unwrap $ .get items 0
                    (:tag kind)
                      if (= kind |patch)
                        match
                          .unwrap $ .get items 1
                          (:list raw-ops)
                            match (edn-diff/edn->twig-changes raw-ops)
                              (:err detail)
                                Result :err $ str |Invalid-changes: detail
                              (:ok changes)
                                match
                                  edn-diff/try-patch-twig-val (encode-optional-store-twig store) changes
                                  (:err error)
                                    Result :err $ str |Invalid-patch: $ edn-diff/twig-patch-error-message error
                                  (:ok next-twig) (decode-twig-nullable-store next-twig)
                          _ $ Result :err |Invalid-changes:expected-list
                        Result :err $ str |Unknown-message-kind: kind
                    _ $ Result :err |Invalid-envelope:expected-tag
                  Result :err |Invalid-envelope:expected-2-items
              _ $ Result :err |Invalid-envelope:expected-list
          :examples $ []
          :schema $ quote $ Fn (Option schema/ClientStore) EdnValue
            -> $ Result (Option schema/ClientStore) String
          :tests $ []
            %{} 'TestEntry (:name |restores-initial-edn-snapshot)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ edn-diff/diff-twig-val (edn-diff/TwigVal :nil)
                      encode-optional-store-twig $ Some expected
                  outcome $ apply-server-patch None wire
                match outcome
                  (:err detail) (raise detail)
                  (:ok actual)
                    if (.some? actual)
                      assert= expected $ .unwrap actual
                      assert |Expected-present-store false
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |restores-incremental-edn-patch)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  before $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  after $ struct-with before (:count 2) (:color |green)
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ edn-diff/diff-twig-val
                      encode-optional-store-twig $ Some before
                      encode-optional-store-twig $ Some after
                  outcome $ apply-server-patch (Some before) wire
                match outcome
                  (:err detail) (raise detail)
                  (:ok actual)
                    if (.some? actual)
                      assert= after $ .unwrap actual
                      assert |Expected-present-store false
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |accepts-legacy-map-snapshot)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ [] $ edn-diff/TwigChange :replace
                      encode-optional-store-twig $ Some expected
                  outcome $ apply-server-patch None wire
                match outcome
                  (:err detail) (raise detail)
                  (:ok actual)
                    if (.some? actual)
                      assert= expected $ .unwrap actual
                      assert |Expected-present-store false
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |preserves-nil-reset)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ edn-diff/diff-twig-val
                      encode-optional-store-twig $ Some expected
                      edn-diff/TwigVal :nil
                match
                  apply-server-patch (Some expected) wire
                  (:err detail) (raise detail)
                  (:ok actual)
                    assert= true $ .none? actual
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-invalid-envelope-and-changes)
              :code $ quote $ do
                each
                  [] (EdnValue :string |bad)
                    EdnValue :list $ []
                    EdnValue :list $ [] (EdnValue :number 42)
                      EdnValue :list $ []
                    EdnValue :list $ [] (EdnValue :tag |wrong)
                      EdnValue :list $ []
                    EdnValue :list $ [] (EdnValue :tag |patch) (EdnValue :number 42)
                  fn (data)
                    fn-type $ Fn EdnValue $ -> Unit
                    match (apply-server-patch None data)
                      (:err detail)
                        assert= true $ not $ empty? detail
                      (:ok _state) (assert |Invalid-message-was-accepted false)
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-invalid-nested-fields)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  valid-ops $ edn-diff/diff-twig-val (edn-diff/TwigVal :nil)
                    encode-optional-store-twig $ Some expected
                each
                  []
                    edn-diff/TwigChange :update (edn-diff/TwigKey :tag |session)
                      edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |id) (edn-diff/TwigVal :string |bad-id)
                    edn-diff/TwigChange :update (edn-diff/TwigKey :tag |router)
                      edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |name) (edn-diff/TwigVal :number 42)
                    edn-diff/TwigChange :update (edn-diff/TwigKey :tag |user)
                      edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |avatar) (edn-diff/TwigVal :number 42)
                    edn-diff/TwigChange :update (edn-diff/TwigKey :tag |session)
                      edn-diff/TwigChange :update (edn-diff/TwigKey :tag |messages)
                        edn-diff/TwigChange :update (edn-diff/TwigKey :string |m1)
                          edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |text) (edn-diff/TwigVal :number 42)
                  fn (bad-op)
                    fn-type $ Fn edn-diff/TwigChange $ -> Unit
                    let
                        wire $ .unwrap $ edn:parse
                          edn-diff/format-patch-frame $ append valid-ops bad-op
                      match (apply-server-patch None wire)
                        (:err detail)
                          assert= true $ not $ empty? detail
                        (:ok _actual) (assert |Corrupt-nested-field-was-accepted false)
              :tags $ #{} :protocol :unit
        'decode-bool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-bool (value) (try-decode-map-as value 'Bool)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result Bool String
            :generics Input
        'decode-client-action $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-action (value)
            if (enum? value)
              match (&enum:nth value 0)
                :session/connect $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :session/connect
                  Result :err "|Operation payload arity mismatch"
                :session/disconnect $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :session/disconnect
                  Result :err "|Operation payload arity mismatch"
                :session/remove-message $ if
                  = 2 $ &enum:count value
                  match
                    try-decode-map-as (&enum:params value) (List String)
                    (:ok params)
                      Result :ok $ schema/Op :session/remove-message $ .unwrap (.get params 0)
                    (:err detail) (Result :err detail)
                  Result :err "|Operation payload arity mismatch"
                :user/log-in $ if
                  = 3 $ &enum:count value
                  match
                    try-decode-map-as (&enum:params value) (List String)
                    (:ok params)
                      Result :ok $ schema/Op :user/log-in
                        .unwrap $ .get params 0
                        .unwrap $ .get params 1
                    (:err detail) (Result :err detail)
                  Result :err "|Operation payload arity mismatch"
                :user/sign-up $ if
                  = 3 $ &enum:count value
                  match
                    try-decode-map-as (&enum:params value) (List String)
                    (:ok params)
                      Result :ok $ schema/Op :user/sign-up
                        .unwrap $ .get params 0
                        .unwrap $ .get params 1
                    (:err detail) (Result :err detail)
                  Result :err "|Operation payload arity mismatch"
                :user/log-out $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :user/log-out
                  Result :err "|Operation payload arity mismatch"
                :router/change $ if
                  = 2 $ &enum:count value
                  match
                    try-decode-map-as (&enum:params value) (List Tag)
                    (:ok params)
                      Result :ok $ schema/Op :router/change $ .unwrap (.get params 0)
                    (:err detail) (Result :err detail)
                  Result :err "|Operation payload arity mismatch"
                :effect/persist $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :effect/persist
                  Result :err "|Operation payload arity mismatch"
                :effect/ping $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :effect/ping
                  Result :err "|Operation payload arity mismatch"
                :effect/pong $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :effect/pong
                  Result :err "|Operation payload arity mismatch"
                :effect/connect $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :effect/connect
                  Result :err "|Operation payload arity mismatch"
                :reel/reset $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :reel/reset
                  Result :err "|Operation payload arity mismatch"
                :reel/merge $ if
                  = 1 $ &enum:count value
                  Result :ok $ schema/Op :reel/merge
                  Result :err "|Operation payload arity mismatch"
                _ $ Result :err "|Unknown client operation"
              Result :err "|Expected an operation enum"
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/Op String
            :generics Input
            :open :decode
        'decode-client-store $ %{} 'CodeEntry (:doc "|在传输边界验证全部具名字段并重建 ClientStore；Router.data 保留开放值。")
          :code $ quote $ defn decode-client-store (value)
            match (decode-source value)
              (:err detail) (Result :err detail)
              (:ok source)
                match (decode-field source :session decode-session)
                  (:err detail) (Result :err detail)
                  (:ok session)
                    match (decode-field source :router decode-router)
                      (:err detail) (Result :err detail)
                      (:ok router)
                        match (decode-field source :logged-in? decode-bool)
                          (:err detail) (Result :err detail)
                          (:ok logged-in?)
                            match (decode-field source :color decode-string)
                              (:err detail) (Result :err detail)
                              (:ok color)
                                match (decode-field source :count decode-number)
                                  (:err detail) (Result :err detail)
                                  (:ok count)
                                    match (decode-field source :reel-length decode-number)
                                      (:err detail) (Result :err detail)
                                      (:ok reel-length)
                                        match (decode-field source :name decode-optional-string)
                                          (:err detail) (Result :err detail)
                                          (:ok name)
                                            match (decode-field source :user decode-nullable-user)
                                              (:err detail) (Result :err detail)
                                              (:ok user)
                                                Result :ok $ schema/ClientStore :session session :router router :logged-in? logged-in? :color color :count count :reel-length reel-length :name name :user user
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/ClientStore String
            :generics Input
            :open :decode
        'decode-client-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-user (value)
            match (decode-source value)
              (:err detail) (Result :err detail)
              (:ok source)
                match (decode-field source :name decode-string)
                  (:err detail) (Result :err detail)
                  (:ok name)
                    match (decode-field source :id decode-string)
                      (:err detail) (Result :err detail)
                      (:ok id)
                        match (decode-field source :nickname decode-string)
                          (:err detail) (Result :err detail)
                          (:ok nickname)
                            match (decode-field source :avatar decode-optional-string)
                              (:err detail) (Result :err detail)
                              (:ok avatar)
                                Result :ok $ schema/ClientUser :name name :id id :nickname nickname :avatar avatar
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/ClientUser String
            :generics Input
            :open :decode
        'decode-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-field (source key decoder)
            match (get source key)
              (:none)
                Result :err $ str |Missing-field: key
              (:some value)
                match (decoder value)
                  (:err detail)
                    Result :err $ str key |: detail
                  (:ok decoded) (Result :ok decoded)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Value) Tag
            Fn Value $ -> $ Result T String
            -> $ Result T String
            :generics Value T
          :tests $ []
            %{} 'TestEntry (:name |preserves-typed-map-value)
              :code $ quote $ match
                decode-field
                  {} $ :count 41
                  , :count decode-open
                (:ok value)
                  assert= 42 $ + value 1
                (:err detail) (raise detail)
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |preserves-nullable-map-value)
              :code $ quote $ let
                  wire-nil $ encode-optional-string None
                assert= (Result :ok wire-nil)
                  decode-field
                    {} $ :data wire-nil
                    , :data decode-open
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-missing-field)
              :code $ quote $ assert= (Result :err |Missing-field::name)
                decode-field ({}) :name decode-string
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |keeps-decoder-error-context)
              :code $ quote $ match
                decode-field
                  {} $ :name 41
                  , :name decode-string
                (:ok value) (raise |Unexpected-decoder-success)
                (:err detail)
                  assert= true $ starts-with? detail |:name:
              :tags $ #{} :protocol :unit
        'decode-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-message (value)
            match (decode-source value)
              (:err detail) (Result :err detail)
              (:ok source)
                match (decode-field source :id decode-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (decode-field source :text decode-string)
                      (:err detail) (Result :err detail)
                      (:ok text)
                        Result :ok $ schema/Message :id id :text text
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/Message String
            :generics Input
            :open :decode
        'decode-messages $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-messages (value)
            match
              try-decode-map-as value $ Map String Dynamic
              (:err detail) (Result :err detail)
              (:ok entries)
                .foldl
                  .to-list $ .keys entries
                  assert-type
                    Result :ok $ {}
                    Result (Map String schema/Message) String
                  fn (acc key)
                    fn-type $ Fn
                      Result (Map String schema/Message) String
                      , String $ ->
                        Result (Map String schema/Message) String
                    match acc
                      (:err detail) (Result :err detail)
                      (:ok decoded)
                        match
                          match (calcit.core/get entries key)
                            (:some value) (decode-message value)
                            (:none) (Result :err "|Missing message entry")
                          (:err detail)
                            Result :err $ str key |: detail
                          (:ok message)
                            Result :ok $ .assoc decoded key message
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Map String schema/Message) String
            :generics Input
          :tests $ [] $ %{} 'TestEntry (:name |preserves-message-option-consumer-contract)
            :code $ quote $ let
                wire-nil $ encode-optional-string None
              assert=
                Result :ok $ {}
                decode-messages $ {}
              assert=
                Result :ok $ {} $ |m (schema/Message :id |m :text "|中文")
                decode-messages $ {} $ |m
                  {} (:id |m) (:text "|中文") (:extra false)
              assert=
                Result :err "|m:decode-map-as failed at $: expected map, got nil"
                decode-messages $ {} $ |m wire-nil
              assert=
                Result :err "|m:decode-map-as failed at $: expected map, got bool"
                decode-messages $ {} $ |m false
              assert=
                Result :err "|m::id:decode-map-as failed at $: expected string, got number"
                decode-messages $ {} $ |m
                  {} (:id 7) (:text false)
              assert=
                Result :err "|m::text:decode-map-as failed at $: expected string, got nil"
                decode-messages $ {} $ |m
                  {} (:id |m) (:text wire-nil)
            :tags $ #{} :unit
        'decode-nullable-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-nullable-number (value)
            if
              or (nil? value)
                match (try-decode-map-as value Unit)
                  (:ok _) true
                  (:err _) false
              Result :ok None
              match (decode-number value)
                (:err detail) (Result :err detail)
                (:ok decoded)
                  Result :ok $ Some decoded
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option Number) String
            :generics Input
            :open :decode
        'decode-nullable-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-nullable-router (value)
            if
              or (nil? value)
                match (try-decode-map-as value Unit)
                  (:ok _) true
                  (:err _) false
              Result :ok None
              match (decode-router value)
                (:err detail) (Result :err detail)
                (:ok decoded)
                  Result :ok $ Some decoded
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option schema/Router) String
            :generics Input
            :open :decode
        'decode-nullable-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-nullable-store (value)
            if
              or (nil? value)
                match (try-decode-map-as value Unit)
                  (:ok _) true
                  (:err _) false
              Result :ok None
              match (decode-client-store value)
                (:err detail) (Result :err detail)
                (:ok decoded)
                  Result :ok $ Some decoded
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option schema/ClientStore) String
            :generics Input
            :open :decode
        'decode-nullable-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-nullable-user (value)
            if
              or (nil? value)
                match (try-decode-map-as value Unit)
                  (:ok _) true
                  (:err _) false
              Result :ok None
              match (decode-client-user value)
                (:err detail) (Result :err detail)
                (:ok decoded)
                  Result :ok $ Some decoded
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option schema/ClientUser) String
            :generics Input
            :open :decode
        'decode-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-number (value) (try-decode-map-as value 'Number)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result Number String
            :generics Input
        'decode-open $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-open (value) (Result :ok value)
          :examples $ []
          :schema $ quote $ Fn Value
            -> $ Result Value String
            :generics Value
          :tests $ []
            %{} 'TestEntry (:name |preserves-opaque-router-data)
              :code $ quote $ let
                  wire-nil $ encode-optional-string None
                  value $ {}
                    :nested $ [] 1 |two wire-nil
                    :enabled? true
                match (decode-open value)
                  (:ok actual) (assert= value actual)
                  (:err detail) (raise detail)
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |preserves-number-result-type)
              :code $ quote $ match (decode-open 41)
                (:ok value)
                  assert= 42 $ + value 1
                (:err detail) (raise detail)
              :tags $ #{} :protocol :unit
        'decode-optional-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-optional-string (value)
            if
              or (nil? value)
                match (try-decode-map-as value Unit)
                  (:ok _) true
                  (:err _) false
              Result :ok None
              match (decode-string value)
                (:err detail) (Result :err detail)
                (:ok decoded)
                  Result :ok $ Some decoded
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option String) String
            :generics Input
            :open :decode
        'decode-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-router (value)
            match (decode-source value)
              (:err detail) (Result :err detail)
              (:ok source)
                match (decode-field source :name decode-tag)
                  (:err detail) (Result :err detail)
                  (:ok name)
                    match (decode-field source :title decode-string)
                      (:err detail) (Result :err detail)
                      (:ok title)
                        match
                          decode-field source :data $ fn (v)
                            fn-type $ Fn Dynamic
                              -> $ Result EdnValue String
                              :open :decode
                            edn:parse $ format-cirru-edn v
                          (:err detail) (Result :err detail)
                          (:ok data)
                            match (decode-field source :router decode-nullable-router)
                              (:err detail) (Result :err detail)
                              (:ok router)
                                Result :ok $ schema/Router :name name :title title :data data :router router
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/Router String
            :generics Input
            :open :decode
        'decode-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-session (value)
            match (decode-source value)
              (:err detail) (Result :err detail)
              (:ok source)
                match (decode-field source :user-id decode-optional-string)
                  (:err detail) (Result :err detail)
                  (:ok user-id)
                    match (decode-field source :id decode-nullable-number)
                      (:err detail) (Result :err detail)
                      (:ok id)
                        match (decode-field source :nickname decode-optional-string)
                          (:err detail) (Result :err detail)
                          (:ok nickname)
                            match (decode-field source :router decode-router)
                              (:err detail) (Result :err detail)
                              (:ok router)
                                match (decode-field source :messages decode-messages)
                                  (:err detail) (Result :err detail)
                                  (:ok messages)
                                    Result :ok $ schema/Session :user-id user-id :id id :nickname nickname :router router :messages messages
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result schema/Session String
            :generics Input
            :open :decode
        'decode-source $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-source (value)
            try-decode-map-as
              match (try-struct->map value)
                (:some m) m
                (:none) value
              Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Map Tag Dynamic) String
            :generics Input
            :open :decode
        'decode-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-string (value) (try-decode-map-as value 'String)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result String String
            :generics Input
        'decode-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-tag (value) (try-decode-map-as value 'Tag)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result Tag String
            :generics Input
        'decode-twig-bool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-bool (v)
            match v
              (:bool b) (Result :ok b)
              _ $ Result :err |Expected-bool
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Bool String
        'decode-twig-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-message (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |text decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok text)
                        Result :ok $ schema/Message :id id :text text
              _ $ Result :err |Expected-message-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result schema/Message String
        'decode-twig-messages $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-messages (v)
            match v
              (:map entries)
                .foldl entries
                  assert-type
                    Result :ok $ {}
                    Result (Map String schema/Message) String
                  fn (acc entry)
                    fn-type $ Fn
                      Result (Map String schema/Message) String
                      , edn-diff/TwigEntry $ ->
                        Result (Map String schema/Message) String
                    match acc
                      (:err detail) (Result :err detail)
                      (:ok m)
                        match (:key entry)
                          (:string k)
                            match
                              decode-twig-message $ :val entry
                              (:err detail) (Result :err detail)
                              (:ok msg)
                                Result :ok $ .assoc m k msg
                          _ $ Result :err |Expected-string-message-key
              _ $ Result :err |Expected-messages-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Map String schema/Message) String
        'decode-twig-nullable-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-nullable-store (v)
            match v
              (:nil) (Result :ok None)
              (:map entries)
                match (twig-field entries |logged-in? decode-twig-bool)
                  (:err detail) (Result :err detail)
                  (:ok logged-in?)
                    match (twig-field entries |session decode-twig-session)
                      (:err detail) (Result :err detail)
                      (:ok session)
                        match (twig-field entries |router decode-twig-router)
                          (:err detail) (Result :err detail)
                          (:ok router)
                            match (twig-field entries |color decode-twig-string)
                              (:err detail) (Result :err detail)
                              (:ok color)
                                match (twig-field entries |count decode-twig-number)
                                  (:err detail) (Result :err detail)
                                  (:ok count)
                                    match (twig-field entries |reel-length decode-twig-number)
                                      (:err detail) (Result :err detail)
                                      (:ok reel-length)
                                        match (twig-field entries |name decode-twig-opt-string)
                                          (:err detail) (Result :err detail)
                                          (:ok name)
                                            match (twig-field entries |user decode-twig-opt-user)
                                              (:err detail) (Result :err detail)
                                              (:ok user)
                                                Result :ok $ Some $ schema/ClientStore :logged-in? logged-in? :session session :router router :color color :count count :reel-length reel-length :name name :user user
              _ $ Result :err |Expected-store-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option schema/ClientStore) String
        'decode-twig-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-number (v)
            match v
              (:number n) (Result :ok n)
              _ $ Result :err |Expected-number
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Number String
        'decode-twig-opt-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-opt-number (v)
            match v
              (:nil) (Result :ok None)
              (:number n)
                Result :ok $ Some n
              _ $ Result :err |Expected-optional-number
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option Number) String
        'decode-twig-opt-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-opt-string (v)
            match v
              (:nil) (Result :ok None)
              (:string s)
                Result :ok $ Some s
              _ $ Result :err |Expected-optional-string
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option String) String
        'decode-twig-opt-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-opt-user (v)
            match v
              (:nil) (Result :ok None)
              _ $ match (decode-twig-user v)
                (:err detail) (Result :err detail)
                (:ok u)
                  Result :ok $ Some u
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option schema/ClientUser) String
        'decode-twig-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-router (v)
            match v
              (:map entries)
                match (twig-field entries |name decode-twig-tag)
                  (:err detail) (Result :err detail)
                  (:ok name)
                    match (twig-field entries |title decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok title)
                        match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |data
                          (:none) (Result :err "|Missing field :data")
                          (:some raw-data)
                            match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |router
                              (:none) (Result :err "|Missing field :router")
                              (:some raw-child)
                                match raw-child
                                  (:nil)
                                    Result :ok $ schema/Router :name name :title title :data (edn-diff/twig-val->edn raw-data) :router None
                                  _ $ match (decode-twig-router raw-child)
                                    (:err detail) (Result :err detail)
                                    (:ok child)
                                      Result :ok $ schema/Router :name name :title title :data (edn-diff/twig-val->edn raw-data) :router $ Some child
              _ $ Result :err |Expected-router-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result schema/Router String
        'decode-twig-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-session (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-opt-number)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |nickname decode-twig-opt-string)
                      (:err detail) (Result :err detail)
                      (:ok nickname)
                        match (twig-field entries |user-id decode-twig-opt-string)
                          (:err detail) (Result :err detail)
                          (:ok user-id)
                            match (twig-field entries |router decode-twig-router)
                              (:err detail) (Result :err detail)
                              (:ok router)
                                match (twig-field entries |messages decode-twig-messages)
                                  (:err detail) (Result :err detail)
                                  (:ok messages)
                                    Result :ok $ schema/Session :id id :nickname nickname :user-id user-id :router router :messages messages
              _ $ Result :err |Expected-session-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result schema/Session String
        'decode-twig-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-string (v)
            match v
              (:string s) (Result :ok s)
              _ $ Result :err |Expected-string
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result String String
        'decode-twig-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-tag (v)
            match v
              (:tag t)
                Result :ok $ to-tag t
              _ $ Result :err |Expected-tag
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Tag String
        'decode-twig-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-user (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |name decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok name)
                        match (twig-field entries |nickname decode-twig-string)
                          (:err detail) (Result :err detail)
                          (:ok nickname)
                            match (twig-field entries |avatar decode-twig-opt-string)
                              (:err detail) (Result :err detail)
                              (:ok avatar)
                                Result :ok $ schema/ClientUser :id id :name name :nickname nickname :avatar avatar
              _ $ Result :err |Expected-user-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result schema/ClientUser String
        'encode-client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-client-store (store)
            .assoc
              .assoc
                .assoc
                  .assoc (&struct:to-map store) :user $ encode-optional-wire (:user store) encode-client-user
                  , :router $ encode-router $ :router store
                , :session $ encode-session $ :session store
              , :name $ encode-optional-string $ :name store
          :examples $ []
          :schema $ quote $ Fn schema/ClientStore
            -> $ Map Tag Dynamic
            :open :decode
        'encode-client-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-client-user (user)
            {}
              :name $ :name user
              :id $ :id user
              :nickname $ :nickname user
              :avatar $ encode-optional-string $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/ClientUser
            -> $ Map Tag $ JsNullish String
          :tests $ [] $ %{} 'TestEntry (:name |preserves-wire-fields)
            :code $ quote $ let
                wire-nil $ encode-optional-string None
              let
                  user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                assert=
                  {} (:name |Ada) (:id |u1) (:nickname |A) (:avatar wire-nil)
                  encode-client-user user
              let
                  user $ schema/ClientUser :name |Bea :id |u2 :nickname |B :avatar $ Some |portrait
                assert=
                  {} (:name |Bea) (:id |u2) (:nickname |B) (:avatar |portrait)
                  encode-client-user user
            :tags $ #{} :portable :protocol
        'encode-optional-store-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-optional-store-twig (store)
            match store
              (:none) (edn-diff/TwigVal :nil)
              (:some present)
                edn-diff/TwigVal :map $ []
                  edn-diff/twig-entry-tag |logged-in? $ edn-diff/TwigVal :bool $ :logged-in? present
                  edn-diff/twig-entry-tag |session $ encode-session-twig $ :session present
                  edn-diff/twig-entry-tag |router $ encode-router-twig $ :router present
                  edn-diff/twig-entry-tag |color $ edn-diff/TwigVal :string $ :color present
                  edn-diff/twig-entry-tag |count $ edn-diff/TwigVal :number $ :count present
                  edn-diff/twig-entry-tag |reel-length $ edn-diff/TwigVal :number $ :reel-length present
                  edn-diff/twig-entry-tag |name $ edn-diff/twig-opt-str $ :name present
                  edn-diff/twig-entry-tag |user $ match (:user present)
                    (:none) (edn-diff/TwigVal :nil)
                    (:some u) (encode-user-twig u)
          :examples $ []
          :schema $ quote $ Fn (Option schema/ClientStore) (-> edn-diff/TwigVal)
        'encode-optional-string $ %{} 'CodeEntry
          :doc "|Project an internal Option<String> to the legacy wire nil/String representation; not an internal absence model."
          :code $ quote $ defn encode-optional-string (value)
            match value
              (:none) nil
              (:some text) text
          :examples $ []
          :schema $ quote $ Fn (Option String)
            -> $ JsNullish String
            :features :js-ffi
        'encode-optional-wire $ %{} 'CodeEntry
          :doc "|Encode absence as the legacy wire nil at serialization and patch boundaries."
          :code $ quote $ defn encode-optional-wire (value encode)
            match value
              (:none) nil
              (:some item) (encode item)
          :examples $ []
          :schema $ quote $ Fn (Option T)
            Fn T $ -> V
            -> $ JsNullish V
            :generics T V
            :features :js-ffi
        'encode-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-router (router)
            .assoc (&struct:to-map router) :router $ encode-optional-wire (:router router) encode-router
          :examples $ []
          :schema $ quote $ Fn schema/Router
            -> $ Map Tag Dynamic
            :open :decode
        'encode-router-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-router-twig (router)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :tag $ to-string (:name router)
              edn-diff/twig-entry-tag |title $ edn-diff/TwigVal :string $ :title router
              edn-diff/twig-entry-tag |data $ .unwrap $ edn-diff/edn->twig-val (:data router)
              edn-diff/twig-entry-tag |router $ match (:router router)
                (:none) (edn-diff/TwigVal :nil)
                (:some child) (encode-router-twig child)
          :examples $ []
          :schema $ quote $ Fn schema/Router (-> edn-diff/TwigVal)
        'encode-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-session (session)
            .assoc
              let
                  wire $ .assoc
                    .assoc (&struct:to-map session) :router $ encode-router $ :router session
                    , :user-id $ encode-optional-string (:user-id session)
                match (:id session)
                  (:none) (.assoc wire :id &unit)
                  (:some value) (.assoc wire :id value)
              , :nickname $ encode-optional-string $ :nickname session
          :examples $ []
          :schema $ quote $ Fn schema/Session
            -> $ Map Tag Dynamic
            :open :decode
        'encode-session-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-session-twig (session)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ match (:id session)
                (:none) (edn-diff/TwigVal :nil)
                (:some id) (edn-diff/TwigVal :number id)
              edn-diff/twig-entry-tag |nickname $ edn-diff/twig-opt-str $ :nickname session
              edn-diff/twig-entry-tag |user-id $ edn-diff/twig-opt-str $ :user-id session
              edn-diff/twig-entry-tag |router $ encode-router-twig $ :router session
              edn-diff/twig-entry-tag |messages $ edn-diff/TwigVal :map $ .foldl
                map-entries $ :messages session
                assert-type ([]) (List edn-diff/TwigEntry)
                fn (acc entry)
                  fn-type $ Fn (List edn-diff/TwigEntry) (MapEntry String schema/Message)
                    -> $ List edn-diff/TwigEntry
                  let
                      msg $ :value entry
                    conj acc $ edn-diff/twig-entry-str (:key entry)
                      edn-diff/TwigVal :map $ []
                        edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id msg
                        edn-diff/twig-entry-tag |text $ edn-diff/TwigVal :string $ :text msg
          :examples $ []
          :schema $ quote $ Fn schema/Session (-> edn-diff/TwigVal)
        'encode-user-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-user-twig (user)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id user
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :string $ :name user
              edn-diff/twig-entry-tag |nickname $ edn-diff/TwigVal :string $ :nickname user
              edn-diff/twig-entry-tag |avatar $ edn-diff/twig-opt-str $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/ClientUser (-> edn-diff/TwigVal)
        'parse-client-action $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-client-action (raw)
            let
                trimmed $ trim raw
                normalized $ cond
                    starts-with? trimmed "|%:: 'Op "
                    str "|[] " $ .slice trimmed 8
                  (starts-with? trimmed "|:: ")
                    str "|[] " $ .slice trimmed 3
                  true |
              if (empty? normalized) (Result :err "|Expected an operation enum")
                match (edn:parse normalized)
                  (:err detail) (Result :err detail)
                  (:ok value)
                    match value
                      (:list items)
                        if (empty? items) (Result :err "|Expected an operation enum")
                          let
                              head $ .unwrap $ .get items 0
                              len $ .len items
                              op-name $ match head
                                (:symbol s) (Some s)
                                (:tag s) (Some s)
                                _ None
                            match op-name
                              (:none) (Result :err "|Expected an operation enum")
                              (:some name)
                                case name
                                  |session/connect $ if (= 1 len)
                                    Result :ok $ schema/Op :session/connect
                                    Result :err "|Operation payload arity mismatch"
                                  |session/disconnect $ if (= 1 len)
                                    Result :ok $ schema/Op :session/disconnect
                                    Result :err "|Operation payload arity mismatch"
                                  |session/remove-message $ if (= 2 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:string id)
                                        Result :ok $ schema/Op :session/remove-message id
                                      _ $ Result :err "|Expected string message id"
                                    Result :err "|Operation payload arity mismatch"
                                  |user/log-in $ if (= 3 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:string username)
                                        match
                                          .unwrap $ .get items 2
                                          (:string password)
                                            Result :ok $ schema/Op :user/log-in username password
                                          _ $ Result :err "|Expected string password"
                                      _ $ Result :err "|Expected string username"
                                    Result :err "|Operation payload arity mismatch"
                                  |user/sign-up $ if (= 3 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:string username)
                                        match
                                          .unwrap $ .get items 2
                                          (:string password)
                                            Result :ok $ schema/Op :user/sign-up username password
                                          _ $ Result :err "|Expected string password"
                                      _ $ Result :err "|Expected string username"
                                    Result :err "|Operation payload arity mismatch"
                                  |user/log-out $ if (= 1 len)
                                    Result :ok $ schema/Op :user/log-out
                                    Result :err "|Operation payload arity mismatch"
                                  |router/change $ if (= 2 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:tag rname)
                                        Result :ok $ schema/Op :router/change $ to-tag rname
                                      _ $ Result :err "|Expected tag router name"
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/persist $ if (= 1 len)
                                    Result :ok $ schema/Op :effect/persist
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/ping $ if (= 1 len)
                                    Result :ok $ schema/Op :effect/ping
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/pong $ if (= 1 len)
                                    Result :ok $ schema/Op :effect/pong
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/connect $ if (= 1 len)
                                    Result :ok $ schema/Op :effect/connect
                                    Result :err "|Operation payload arity mismatch"
                                  |reel/reset $ if (= 1 len)
                                    Result :ok $ schema/Op :reel/reset
                                    Result :err "|Operation payload arity mismatch"
                                  |reel/merge $ if (= 1 len)
                                    Result :ok $ schema/Op :reel/merge
                                    Result :err "|Operation payload arity mismatch"
                                  name $ Result :err "|Unknown client operation"
                      _ $ Result :err "|Expected an operation enum"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result schema/Op String
          :tests $ []
            %{} 'TestEntry (:name |accepts-anonymous-sign-up)
              :code $ quote $ assert=
                Result :ok $ schema/Op :user/sign-up |Ada |secret
                parse-client-action "|:: :user/sign-up |Ada |secret"
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |accepts-nominal-log-in)
              :code $ quote $ assert=
                Result :ok $ schema/Op :user/log-in |Ada |secret
                parse-client-action $ format-cirru-edn $ schema/Op :user/log-in |Ada |secret
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |accepts-router-and-empty-actions)
              :code $ quote $ do
                assert=
                  Result :ok $ schema/Op :router/change :profile
                  parse-client-action "|:: :router/change :profile"
                assert=
                  Result :ok $ schema/Op :user/log-out
                  parse-client-action "|:: :user/log-out"
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-invalid-action-payload)
              :code $ quote $ assert= true
                .err? $ parse-client-action "|:: :user/sign-up |Ada 3"
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-extra-and-missing-action-payload)
              :code $ quote $ do
                assert= true $ .err? $ parse-client-action "|:: :user/sign-up |Ada"
                assert= true $ .err? $ parse-client-action "|:: :user/log-out |extra"
                assert= true $ .err? $ parse-client-action "|:: :router/change |profile"
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-unknown-and-malformed-action)
              :code $ quote $ do
                assert= true $ .err? $ parse-client-action "|:: :unknown"
                assert= true $ .err? $ parse-client-action |{}
                assert= true $ .err? $ parse-client-action |not-cirru-edn
              :tags $ #{} :protocol :unit
        'patch-class-mapper $ %{} 'CodeEntry
          :doc "|恢复传输 change-op 的名义定义；payload 仍由 apply-server-patch 验证，不把 class mapper 当作 decoder。"
          :code $ quote $ def patch-class-mapper ({})
          :examples $ []
          :schema $ quote $ Map Tag Any
        'receive-server-patch! $ %{} 'CodeEntry (:doc "|只在 patch 与完整结果解码都成功后更新客户端 Ref。")
          :code $ quote $ defn receive-server-patch! (target data)
            match
              apply-server-patch (deref target) data
              (:err detail) (Result :err detail)
              (:ok next-store)
                do (reset! target next-store) (Result :ok &unit)
          :examples $ []
          :schema $ quote $ Fn
            Ref $ Option schema/ClientStore
            , EdnValue
              -> $ Result Unit String
              :features :state
          :tests $ []
            %{} 'TestEntry (:name |rejects-invalid-result-without-publishing)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  target $ ref $ Some expected
                  before $ do
                    reset! target $ Some expected
                    deref target
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ [] $ edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |count) (edn-diff/TwigVal :string |wrong-count)
                match (receive-server-patch! target wire)
                  (:err detail)
                    assert= true $ includes? detail |count
                  (:ok _value) (assert |Invalid-store-was-published false)
                assert= before $ deref target
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-partially-applied-invalid-patch)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  target $ ref $ Some expected
                  before $ do
                    reset! target $ Some expected
                    deref target
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ []
                      edn-diff/TwigChange :assoc (edn-diff/TwigKey :tag |count) (edn-diff/TwigVal :number 2)
                      edn-diff/TwigChange :update (edn-diff/TwigKey :tag |session)
                        edn-diff/TwigChange :update (edn-diff/TwigKey :tag |missing)
                          edn-diff/TwigChange :replace $ edn-diff/TwigVal :number 3
                match (receive-server-patch! target wire)
                  (:err detail)
                    assert= true $ includes? detail |Invalid-patch:
                  (:ok _value) (assert |Malformed-patch-was-published false)
                assert= before $ deref target
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |rejects-invalid-operation-payload)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  target $ ref $ Some expected
                  before $ do
                    reset! target $ Some expected
                    deref target
                  wire $ EdnValue :list $ [] (EdnValue :tag |patch)
                    EdnValue :list $ [] $ EdnValue :list
                      [] (EdnValue :tag |vec-drop) (EdnValue :string |bad)
                match (receive-server-patch! target wire)
                  (:err detail)
                    assert= true $ includes? detail |Invalid-changes:
                  (:ok _value) (assert |Bad-operation-payload-was-published false)
                assert= before $ deref target
              :tags $ #{} :protocol :unit
            %{} 'TestEntry (:name |publishes-valid-edn-snapshot)
              :code $ quote $ let
                  router $ schema/Router :name :profile :title |Profile :data
                    .unwrap $ edn:parse "|{} (:open ([] 1 |two))"
                    , :router $ Some
                      schema/Router :name :child :title |Child :data (EdnValue :nil) :router None
                  session $ struct-with schema/session
                    :id $ Some 1
                    :router router
                    :messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                  fixture-user $ schema/ClientUser :name |Ada :id |u1 :nickname |A :avatar None
                  expected $ schema/ClientStore :session session :router router :logged-in? true :color |blue :count 1 :reel-length 0 :name None :user $ Some fixture-user
                  target $ ref $ Some expected
                  wire $ .unwrap $ edn:parse
                    edn-diff/format-patch-frame $ edn-diff/diff-twig-val (edn-diff/TwigVal :nil)
                      encode-optional-store-twig $ Some expected
                reset! target None
                match (receive-server-patch! target wire)
                  (:err detail) (raise detail)
                  (:ok value) (assert= &unit value)
                let
                    actual $ deref target
                  if (.some? actual)
                    assert= expected $ .unwrap actual
                    assert |Valid-store-was-not-published false
              :tags $ #{} :protocol :unit
        'twig-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-field (entries key-name decoder)
            match
              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag key-name
              (:none)
                Result :err $ str "|Missing field :" key-name
              (:some val)
                match (decoder val)
                  (:ok decoded) (Result :ok decoded)
                  (:err detail)
                    Result :err $ str "|Invalid field :" key-name "| - " detail
          :examples $ []
          :schema $ quote $ Fn (List edn-diff/TwigEntry) String
            Fn edn-diff/TwigVal $ -> $ Result T String
            -> $ Result T String
            :generics T
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.protocol
          :require (cumulo-reel.schema :as schema) (recollect.edn-diff :as edn-diff)
    'cumulo-reel.app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number cumulo-reel.schema/ClientStore)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if
              file-exists? $ dbg storage-file
              do (println "|Found local EDN data")
                match
                  try-parse-cirru-edn-as (read-text! storage-file) cumulo-reel.schema/Database
                  (:ok parsed) parsed
                  (:err msg) (raise msg)
              do (println "|Found no data") database
          :examples $ []
          :schema $ quote $ Ref cumulo-reel.schema/Database
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState cumulo-reel.schema/Database)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            cumulo-reel.core/ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState cumulo-reel.schema/Database)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ generate-id!
                op-time $ now-ms
              if config/dev? $ println |Dispatch! (str op) sid
              match op
                (:effect/persist) (persist-db!)
                _ $ do
                  reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
                  , &unit
          :examples $ []
          :schema $ quote $ Fn cumulo-reel.schema/Op Number (-> Unit) (:features :io :state)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ local-month-day!
                backup-dir $ path-join calcit-dirname |backups
                month-dir $ path-join backup-dir $ str
                  .unwrap $ calcit.core/get now :month
              path-join month-dir $ str
                .unwrap $ calcit.core/get now :day
                , |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                p? $ get-env |port
                port $ resolve-server-port p? $ :port config/site
              run-server! port
              println $ str "|Server started on port:" port
            ; "|init it before doing multi-threading"
            identity @*reader-reel
            every! 200 $ fn () $ render-loop!
            every! 600000 $ fn () $ persist-db!
            on-interrupt! on-exit!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (; println "|exit code is...") (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                reel $ deref *reel
                file-content $ format-cirru-edn $ struct-with (assert-type reel.:db 'cumulo-reel.schema/Database)
                  :sessions $ {}
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-text! storage-path file-content
              check-write-text! backup-path file-content
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated.") (reset-twig-memos!)
            reset! *reel $ refresh-reel @*reel @*initial-db updater-from-record
            sync-clients! @*reader-reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'resolve-server-port $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn resolve-server-port (configured default-port)
            match configured
              (:none) default-port
              (:some text)
                match (parse-float text)
                  (:ok port)
                    if
                      and (>= port 0) (<= port 65535)
                        = (floor port) port
                      , port $ raise $ str |Invalid-server-port: text
                  (:err _)
                    raise $ str |Invalid-server-port: text
          :examples $ []
          :schema $ quote $ Fn (Option String) Number (-> Number)
          :tests $ []
            %{} 'TestEntry (:name |accepts-configured-integer)
              :code $ quote $ assert= 9000
                resolve-server-port (Some |9000) 5021
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |uses-default-for-missing-setting)
              :code $ quote $ assert= 5021 (resolve-server-port None 5021)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |supports-ephemeral-port)
              :code $ quote $ assert= 0
                resolve-server-port (Some |0) 5021
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-invalid-text)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |oops) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-negative)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |-1) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-out-of-range)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |65536) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-fractional)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |2.5) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-nan)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |NaN) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
            %{} 'TestEntry (:name |rejects-infinity)
              :code $ quote $ assert= true
                try
                  do
                    resolve-server-port (Some |Infinity) 5021
                    , false
                  fn (error) (starts-with? error |Invalid-server-port:)
              :tags $ #{} :server :unit
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            serve! port $ fn (data)
              match data
                (:connect sid)
                  do
                    dispatch! (cumulo-reel.schema/Op :session/connect) sid
                    println "|New client."
                (:message sid msg)
                  match (cumulo-reel.app.protocol/parse-client-action msg)
                    (:ok action) (dispatch! action sid)
                    (:err error) (eprintln "|Invalid client action:" error)
                (:disconnect sid)
                  do (println "|Client closed!")
                    dispatch! (cumulo-reel.schema/Op :session/disconnect) sid
                (:blob sid) (eprintln "|Unexpected binary message from:" sid)
          :examples $ []
          :schema $ quote $ Fn Number (-> ws-edn.server/NodeWebSocketServerHost) (:features :io :js-ffi :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            each! $ fn (sid)
              let
                  db $ assert-type reel.:db 'cumulo-reel.schema/Database
                  records reel.:records
                  session $ assert-type
                    match (get db.:sessions sid)
                      (:some found) found
                      (:none) cumulo-reel.schema/session
                    , 'cumulo-reel.schema/Session
                  old-twig $ cumulo-reel.app.protocol/encode-optional-store-twig $ get @*client-caches sid
                  new-store $ twig-container db session records
                  new-twig $ cumulo-reel.app.protocol/encode-optional-store-twig $ Some new-store
                  changes $ edn-diff/diff-twig-val old-twig new-twig
                if
                  not $ empty? changes
                  do
                    send! sid $ edn-diff/format-patch-frame changes
                    swap! *client-caches
                      fn (current key value) (.assoc current key value)
                      , sid new-store
                    , &unit
                  , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (cumulo-reel.core/ReelState cumulo-reel.schema/Database) (-> Unit) (:features :io :state)
        'updater-from-record $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater-from-record (db op sid op-id op-time)
            let
                typed-op $ match op
                  (:string raw)
                    match (cumulo-reel.app.protocol/parse-client-action raw)
                      (:ok parsed) parsed
                      (:err detail) (raise detail)
                  _ $ raise |Invalid-record-operation
                typed-sid $ match sid
                  (:number n) n
                  _ $ raise |Invalid-record-sid
                typed-id $ match op-id
                  (:string s) s
                  _ $ raise |Invalid-record-op-id
                typed-time $ match op-time
                  (:number n) n
                  _ $ raise |Invalid-record-op-time
              updater db typed-op typed-sid typed-id typed-time
          :examples $ []
          :schema $ quote $ Fn cumulo-reel.schema/Database EdnValue EdnValue EdnValue EdnValue (-> cumulo-reel.schema/Database) (:features :io)
          :tests $ [] $ %{} 'TestEntry (:name |replays-legacy-connect-operation)
            :code $ quote $ assert=
              updater database (cumulo-reel.schema/Op :session/connect) 1 |op-1 0
              updater-from-record database (EdnValue :string "|:: :session/connect") (EdnValue :number 1) (EdnValue :string |op-1) (EdnValue :number 0)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.server
          :require
            cumulo-reel.schema :refer $ database session user router
            cumulo-reel.app.updater :refer $ updater
            cumulo-reel.core :refer $ reel-reducer refresh-reel reel-schema
            cumulo-reel.app.config :as config
            cumulo-reel.app.twig.container :refer $ twig-container reset-twig-memos!
            cumulo-reel.$meta :refer $ calcit-dirname
            cumulo-reel.app.server-ws :refer $ serve! send! each!
            js-ffi.node :refer $ file-exists? read-text! path-join
            js-ffi.shared :refer $ now-ms
            cumulo-reel.app.server-host :refer $ check-write-text! local-month-day! every! on-interrupt!
            recollect.edn-diff :as edn-diff
    'cumulo-reel.app.server-host $ %{} 'FileEntry
      :defs $ {}
        'LocalDateHost $ %{} 'CodeEntry (:doc "|仅暴露备份命名所需的宿主本地月、日读取。")
          :code $ quote $ deftrait LocalDateHost
            .get-month $ Fn cumulo-reel.app.server-host/LocalDateHost $ -> Number
            .get-date $ Fn cumulo-reel.app.server-host/LocalDateHost $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:get-date |getDate) (:get-month |getMonth)
          :schema $ quote Trait
        'NodeProcessHost $ %{} 'CodeEntry (:doc "|仅用于订阅 Node 的 SIGINT 信号。")
          :code $ quote $ deftrait NodeProcessHost
            .on $ Fn cumulo-reel.app.server-host/NodeProcessHost String
              Fn String Number $ -> Unit
              -> cumulo-reel.app.server-host/NodeProcessHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} $ :on |on
          :schema $ quote Trait
        'check-write-text! $ %{} 'CodeEntry (:doc "|内容未变时跳过写入，按需建立一级备份目录。")
          :code $ quote $ defn check-write-text! (path content)
            let
                parent $ path-dirname path
              ensure-directory! parent
              if (file-exists? path)
                if
                  = (read-text! path) content
                  , &unit $ write-text! path content
                write-text! path content
              , &unit
          :examples $ []
          :schema $ quote $ Fn String String (-> Unit) (:features :js-ffi)
        'ensure-directory! $ %{} 'CodeEntry (:doc "|递归建立缺少的父目录，避免备份月份目录不存在时写入失败。")
          :code $ quote $ defn ensure-directory! (directory)
            if (file-exists? directory) &unit $ do
              ensure-directory! $ path-dirname directory
              mkdir! directory
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'every! $ %{} 'CodeEntry (:doc "|由 Node 宿主重复调度 Unit 回调。")
          :code $ quote $ defn every! (delay callback) (js/setInterval callback delay) &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'local-month-day! $ %{} 'CodeEntry (:doc "|读取 Node 宿主本地时区的月份与日期。")
          :code $ quote $ defn local-month-day! ()
            let
                date $ js-cast (calcit.js/new js/Date) 'LocalDateHost
              {}
                :month $ inc $ date .get-month
                :day $ date .get-date
          :examples $ []
          :schema $ quote $ Fn
            -> $ Map Tag Number
            :features :js-ffi
        'on-interrupt! $ %{} 'CodeEntry (:doc "|将 SIGINT 交给业务退出回调，而不依赖 native CLI 注入。")
          :code $ quote $ defn on-interrupt! (callback)
            let
                proc $ js-cast js/process 'NodeProcessHost
              proc .on |SIGINT $ fn (signal-name signal-number)
                fn-type $ Fn String Number $ -> Unit
                callback
                , &unit
              , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.server-host
          :require $ js-ffi.node :refer $ file-exists? read-text! write-text! mkdir! path-dirname
    'cumulo-reel.app.server-ws $ %{} 'FileEntry
      :defs $ {}
        '*clients $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *clients ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number ws-edn.server/NodeWebSocketHost)
        '*next-sid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *next-sid 0
          :examples $ []
          :schema $ quote $ Ref Number
        'SocketEvent $ %{} 'CodeEntry (:doc "|适配器向业务层报告的连接、原始文本消息、断线和二进制通知。")
          :code $ quote $ defenum SocketEvent (:connect Number) (:message Number String) (:disconnect Number) (:blob Number)
          :examples $ []
          :schema $ quote EnumDef
        'close-session! $ %{} 'CodeEntry (:doc "|连接关闭或错误只通知业务层一次断线。")
          :code $ quote $ defn close-session! (sid on-event)
            match (get @*clients sid)
              (:some _)
                do
                  reset! *clients $ .dissoc @*clients sid
                  on-event $ SocketEvent :disconnect sid
              (:none) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn SocketEvent $ -> Unit
            -> Unit
            :features :state
          :tests $ [] $ %{} 'TestEntry (:name |ignores-unknown-session)
            :code $ quote $ let
                calls $ ref 0
              reset! *clients $ {}
              close-session! 12 $ fn (event) (swap! calls inc) &unit
              assert= 0 @calls
        'each! $ %{} 'CodeEntry (:doc "|只遍历当前仍连接的 Number session ID。")
          :code $ quote $ defn each! (handler)
            each (keys @*clients) handler
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn Number $ -> Unit
            -> Unit
            :features :state
          :tests $ [] $ %{} 'TestEntry (:name |skips-disconnected-sessions)
            :code $ quote $ let
                seen $ ref $ assert-type ([]) (List Number)
              reset! *clients $ {}
              each! $ fn (sid) (swap! seen conj sid) &unit
              assert= ([]) @seen
        'send! $ %{} 'CodeEntry (:doc "|按 Number session ID 发送原始 Cirru EDN 文本。")
          :code $ quote $ defn send! (sid message)
            match
              get
                assert-type @*clients $ Map Number ws-edn.server/NodeWebSocketHost
                , sid
              (:some socket)
                let
                    socket $ assert-type socket 'ws-edn.server/NodeWebSocketHost
                  socket .send message
              (:none) (eprintln |WebSocket-client-missing: sid)
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number String (-> Unit) (:features :io :js-ffi :state)
        'serve! $ %{} 'CodeEntry
          :doc "|启动 Node WebSocket server，保留 Number SID 与原事件语义。可选 WSS_BIND_ADDRESS 指定监听地址；未设置保持原宿主默认，空字符串明确拒绝。"
          :code $ quote $ defn serve! (port on-event)
            let
                server $ js-cast
                  calcit.js/new WebSocketServer $ server-options port $ get-env |WSS_BIND_ADDRESS
                  , 'ws-edn.server/NodeWebSocketServerHost
              server .on |connection $ fn (raw-socket _request)
                fn-type $ Fn JsObject JsObject (-> Unit) (:features :io :js-ffi :state)
                let
                    socket $ js-cast raw-socket 'ws-edn.server/NodeWebSocketHost
                    sid $ inc @*next-sid
                  reset! *next-sid sid
                  swap! *clients
                    fn (current key value) (.assoc current key value)
                    , sid socket
                  on-event $ SocketEvent :connect sid
                  .on-message socket |message $ fn (raw-data binary?)
                    fn-type $ Fn ws-edn.server/NodeDataHost Bool $ -> Unit
                    if binary?
                      on-event $ SocketEvent :blob sid
                      on-event $ SocketEvent :message sid $ node-data-string raw-data
                    , &unit
                  socket .on |close $ fn (_code _reason)
                    fn-type $ Fn JsObject JsObject (-> Unit) (:features :io :js-ffi :state)
                    close-session! sid on-event
                    , &unit
                  socket .on |error $ fn (error)
                    fn-type $ Fn JsObject (-> Unit) (:features :io :js-ffi :state)
                    eprintln |WebSocket-client-error: error
                    close-session! sid on-event
                    , &unit
                  , &unit
                , &unit
              server .on |error $ fn (error)
                fn-type $ Fn JsObject (-> Unit) (:features :io :js-ffi :state)
                eprintln |WebSocket-server-error: error
                quit! 1
                , &unit
              , server
          :examples $ []
          :schema $ quote $ Fn Number
            Fn SocketEvent $ -> Unit
            -> ws-edn.server/NodeWebSocketServerHost
            :features :io :js-ffi :state
        'server-options $ %{} 'CodeEntry
          :doc "|生成 Node WebSocket 配置；缺失地址保留宿主默认监听，显式空地址拒绝，不替换为全网卡。"
          :code $ quote $ defn server-options (port bind-address)
            match bind-address
              (:none) (calcit.js/&js-object :port port)
              (:some address)
                if (= address |) (raise "|WSS_BIND_ADDRESS must not be empty") (calcit.js/&js-object :port port :host address)
          :examples $ []
          :schema $ quote $ Fn Number (Option String) (-> JsObject) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.server-ws
          :require
            |ws :refer $ WebSocketServer
            ws-edn.server :refer $ node-data-string
            js-ffi.contract :as contract
    'cumulo-reel.app.storage $ %{} 'FileEntry
      :defs $ {}
        'decode-database $ %{} 'CodeEntry
          :doc "|Validate persisted Database/User fields and map keys before constructing business Structs. Legacy user nil/String avatars and current Option avatars are accepted. Legacy sessions are decoded; the writer still persists an empty session map. Pages values remain opaque and unchanged."
          :code $ quote $ defn decode-database (value)
            let
                source $ require-decoded $ protocol/decode-source value
              schema/Database :users
                match (calcit.core/get source :users)
                  (:some value) (decode-users value)
                  (:none) (raise "|Missing :users field in database")
                , :sessions
                  match (calcit.core/get source :sessions)
                    (:some value) (decode-sessions value)
                    (:none) (raise "|Missing :sessions field in database")
                  , :pages $ match (calcit.core/get source :pages)
                    (:some value)
                      filter-map-kv
                        decode-map-as value $ Map Tag Dynamic
                        fn (k v)
                          fn-type $ Fn Tag Dynamic
                            -> $ MapEntryDecision Tag EdnValue
                            :open :decode
                          MapEntryDecision :keep k $ require-decoded $ edn:parse (format-cirru-edn v)
                    (:none) (raise "|Missing :pages field in database")
          :examples $ []
          :schema $ quote $ Fn Input (-> schema/Database) (:generics Input) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |restores-legacy-user-database)
              :code $ quote $ let
                  wire-nil $ protocol/encode-optional-string None
                  raw $ {}
                    :users $ {}
                      |u1 $ {} (:id |u1) (:name |Ada) (:nickname |A) (:password |old-hash) (:avatar wire-nil)
                      |u2 $ {} (:id |u2) (:name |Bea) (:nickname |B) (:password |other-hash) (:avatar |portrait)
                    :sessions $ {} $ 1
                      {} (:id 1) (:user-id |u1) (:nickname wire-nil)
                        :router $ {} (:name :home) (:title |Home) (:router wire-nil) (:data wire-nil)
                        :messages $ {}
                    :pages $ {} $ :home ([] 1 |two)
                  actual $ cumulo-reel.app.storage/decode-database raw
                  persisted $ struct-with actual $ :sessions ({})
                assert=
                  Some $ cumulo-reel.schema/User :id |u1 :name |Ada :nickname |A :password |old-hash :avatar None
                  calcit.core/get (:users actual) |u1
                assert= (Some |portrait)
                  :avatar $ .unwrap $ calcit.core/get (:users actual) |u2
                assert= (Some 1)
                  :id $ .unwrap $ calcit.core/get (:sessions actual) 1
                assert= (Some |u1)
                  :user-id $ .unwrap $ calcit.core/get (:sessions actual) 1
                assert=
                  {} $ :home $ .unwrap (edn:parse "|[] 1 |two")
                  :pages actual
                assert= persisted $ cumulo-reel.app.storage/decode-database $ &struct:to-map persisted
              :tags $ #{} :storage
            %{} 'TestEntry (:name |rejects-invalid-stored-user-avatar)
              :code $ quote $ let
                  raw $ {}
                    :users $ {} $ |u1
                      {} (:id |u1) (:name |Ada) (:nickname |A) (:password |old-hash) (:avatar 42)
                    :sessions $ {}
                    :pages $ {}
                  rejected $ try
                    do (cumulo-reel.app.storage/decode-database raw) false
                    fn (message)
                      fn-type $ Fn String $ -> Bool
                      not $ empty? message
                assert= true rejected
              :tags $ #{} :storage
            %{} 'TestEntry (:name |preserves-database-option-consumer-errors)
              :code $ quote $ let
                  wire-nil $ protocol/encode-optional-string None
                  error-of $ fn (raw)
                    fn-type $ Fn Input (-> String) (:generics Input)
                    try
                      let () (cumulo-reel.app.storage/decode-database raw) |unexpected-success
                      fn (message)
                        fn-type $ Fn String $ -> String
                        , message
                  nil-error "|decode-map-as failed at $: expected map, got nil"
                assert= "|Missing :users field in database" $ error-of $ {}
                assert= nil-error $ error-of $ {} (:users wire-nil) (:sessions false) (:pages false)
                assert= nil-error $ error-of $ {}
                  :users $ {}
                  :sessions wire-nil
                  :pages false
                assert= nil-error $ error-of $ {}
                  :users $ {}
                  :sessions $ {}
                  :pages wire-nil
                assert= "|decode-map-as failed at $: expected map, got bool" $ error-of $ {}
                  :users $ {}
                  :sessions $ {}
                  :pages false
                assert= "|decode-map-as failed at $: expected map, got number" $ error-of $ {} (:users 0) (:sessions false) (:pages false)
              :tags $ #{} :storage
        'decode-sessions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-sessions (value)
            filter-map-kv
              decode-map-as value $ Map Number Dynamic
              fn (key value)
                fn-type $ Fn Number Dynamic
                  -> $ MapEntryDecision Number schema/Session
                  :open :decode
                MapEntryDecision :keep key $ require-decoded $ protocol/decode-session value
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Number schema/Session
            :generics Input
            :open :decode
        'decode-stored-avatar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-stored-avatar (value)
            if (enum? value)
              match value
                (:none) (Result :ok None)
                (:some avatar)
                  match (protocol/decode-string avatar)
                    (:err detail) (Result :err detail)
                    (:ok decoded)
                      Result :ok $ Some decoded
                _ $ Result :err |Expected-stored-avatar-Option
              protocol/decode-optional-string value
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (Option String) String
            :generics Input
            :open :decode
        'decode-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-user (value)
            let
                source $ require-decoded $ protocol/decode-source value
              schema/User :name
                require-decoded $ protocol/decode-field source :name protocol/decode-string
                , :id
                  require-decoded $ protocol/decode-field source :id protocol/decode-string
                  , :nickname
                    require-decoded $ protocol/decode-field source :nickname protocol/decode-string
                    , :avatar
                      require-decoded $ protocol/decode-field source :avatar decode-stored-avatar
                      , :password $ require-decoded $ protocol/decode-field source :password protocol/decode-string
          :examples $ []
          :schema $ quote $ Fn Input (-> schema/User) (:generics Input) (:open :decode)
        'decode-users $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-users (value)
            filter-map-kv
              decode-map-as value $ Map String Dynamic
              fn (key value)
                fn-type $ Fn String Dynamic
                  -> $ MapEntryDecision String schema/User
                  :open :decode
                MapEntryDecision :keep key $ decode-user value
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map String schema/User
            :generics Input
            :open :decode
        'require-decoded $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn require-decoded (result)
            match result
              (:err detail)
                raise $ str |Invalid-storage: detail
              (:ok value) value
          :examples $ []
          :schema $ quote $ Fn (Result T String) (-> T) (:generics T)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.storage
          :require (cumulo-reel.schema :as schema) (cumulo-reel.app.protocol :as protocol)
    'cumulo-reel.app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'rand-hex-color! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rand-hex-color! ()
            let
                f $ js-cast randomcolor-host $ Fn (-> JsObject) (:features :js-ffi)
              contract/expect-string |randomcolor $ f
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'reset-twig-memos! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reset-twig-memos! () &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
          :tests $ [] $ %{} 'TestEntry
            :name |keeps-typed-projections-and-releases-old-contexts
            :code $ quote $ do
              assert= (twig-user schema/user) (twig-user schema/user)
              assert= ({})
                twig-members (:sessions schema/database) (:users schema/database)
              assert= &unit $ reset-twig-memos!
            :tags $ #{} :server :unit
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session records)
            let
                logged-in? $ .some? $ :user-id session
                router $ :router session
                router-name router.:name
                pages db.:pages
                sessions db.:sessions
                users db.:users
                user-id $ match (:user-id session)
                  (:none) |guest
                  (:some id) id
                user $ assert-type
                  match (get users user-id)
                    (:some found) found
                    (:none) schema/user
                  , schema/User
                absent None
              schema/ClientStore :logged-in? logged-in? :session session :reel-length (.len records) :router
                if logged-in?
                  struct-with router $ :data $ case router-name
                    :home $ .unwrap $ edn:parse (format-cirru-edn pages)
                    :profile $ .unwrap $ edn:parse
                      format-cirru-edn $ twig-members sessions users
                    router-name $ EdnValue :map $ {}
                  , router
                , :count (.len sessions) :color (rand-hex-color!) :name absent :user $ if logged-in?
                  Some $ twig-user user
                  , None
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Session (List Item) (-> schema/ClientStore) (:generics Item) (:features :state)
        'twig-members $ %{} 'CodeEntry
          :doc "|Project session member names into the legacy router wire map. Internal session absence uses Option; output nil/String values preserve the existing client wire protocol."
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              fn-type $ Fn Number schema/Session $ ->
                MapEntryDecision Number $ JsNullish String
              MapEntryDecision :keep sid $ cumulo-reel.app.protocol/encode-optional-string $ match (:user-id session)
                (:none) None
                (:some id)
                  match (get users id)
                    (:none) None
                    (:some user)
                      Some $ :name user
          :examples $ []
          :schema $ quote $ Fn (Map Number schema/Session) (Map String schema/User)
            -> $ Map Number $ JsNullish String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.twig.container
          :require
            cumulo-reel.app.twig.user :refer $ twig-user
            cumulo-reel.schema :as schema
            |randomcolor :default randomcolor-host
            js-ffi.contract :as contract
    'cumulo-reel.app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user)
            schema/ClientUser :name (:name user) :id (:id user) :nickname (:nickname user) :avatar $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/User (-> schema/ClientUser)
          :tests $ [] $ %{} 'TestEntry (:name |omits-password)
            :code $ quote $ let
                user $ struct-with schema/user (:name |Ada) (:id |u1) (:nickname |Ada) (:password |secret)
                client-user $ twig-user user
              assert=
                schema/ClientUser :name |Ada :id |u1 :nickname |Ada :avatar None
                , client-user
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.twig.user
          :require $ cumulo-reel.schema :as schema
    'cumulo-reel.app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message op-data) (session/remove-message db op-data sid op-id op-time)
              (:user/log-in username password) (user/log-in db username password sid op-id op-time)
              (:user/sign-up username password) (user/sign-up db username password sid op-id op-time)
              (:user/log-out) (user/log-out db sid op-id op-time)
              (:router/change data) (router/change db data sid op-id op-time)
              _ $ do (eprintln "|Unknown op" op) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Op Number String Number (-> schema/Database) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.updater
          :require (cumulo-reel.app.updater.session :as session) (cumulo-reel.app.updater.user :as user) (cumulo-reel.app.updater.router :as router) (cumulo-reel.schema :as schema)
            respo-message.updater :refer $ update-messages
    'cumulo-reel.app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db route-name sid op-id op-time)
            let
                session $ assert-type
                  match (get db.:sessions sid)
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :router
                  struct-with schema/router $ :name route-name
              struct-with db $ :sessions $ .assoc db.:sessions sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database Tag Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.updater.router
          :require $ cumulo-reel.schema :as schema
    'cumulo-reel.app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            struct-with db $ :sessions $ .assoc (:sessions db) sid
              struct-with schema/session $ :id $ Some sid
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            struct-with db $ :sessions $ .dissoc db.:sessions sid
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message-id sid op-id op-time)
            let
                session $ assert-type
                  match (get db.:sessions sid)
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :messages (.dissoc session.:messages message-id)
              struct-with db $ :sessions $ .assoc db.:sessions sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database String Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.updater.session
          :require $ cumulo-reel.schema :as schema
    'cumulo-reel.app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db username password sid op-id op-time)
            let
                maybe-user $ find
                  .to-list $ .distinct-values db.:users
                  fn (user)
                    fn-type $ Fn schema/User $ -> Bool
                    = username user.:name
                session $ assert-type
                  match (get db.:sessions sid)
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ match maybe-user
                  (:some user)
                    if
                      = (md5 password) user.:password
                      struct-with session $ :user-id $ Some user.:id
                      struct-with session $ :messages $ .assoc session.:messages op-id
                        schema/Message :id op-id :text $ str "|Wrong password for " username
                  (:none)
                    struct-with session $ :messages $ .assoc session.:messages op-id
                      schema/Message :id op-id :text $ str "|No user named: " username
              struct-with db $ :sessions $ .assoc db.:sessions sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number String Number (-> schema/Database)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid op-id op-time)
            let
                session $ assert-type
                  match (get db.:sessions sid)
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :user-id None
              struct-with db $ :sessions $ .assoc db.:sessions sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'md5 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn md5 (text)
            let
                f $ js-cast md5-host $ Fn String (-> JsObject) (:features :js-ffi)
              contract/expect-string |md5 $ f text
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db username password sid op-id op-time)
            let
                maybe-user $ find
                  .to-list $ .distinct-values db.:users
                  fn (user)
                    fn-type $ Fn schema/User $ -> Bool
                    = username user.:name
                session $ assert-type
                  match (get db.:sessions sid)
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
              if (.some? maybe-user)
                let
                    next-session $ struct-with session $ :messages
                      .assoc session.:messages op-id $ schema/Message :id op-id :text $ str "|Name is taken: " username
                  struct-with db $ :sessions $ .assoc db.:sessions sid next-session
                let
                    next-session $ struct-with session $ :user-id (Some op-id)
                    next-user $ struct-with schema/user (:id op-id) (:name username) (:nickname username)
                      :password $ md5 password
                      :avatar None
                  struct-with db
                    :sessions $ .assoc db.:sessions sid next-session
                    :users $ .assoc db.:users op-id next-user
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.app.updater.user
          :require (cumulo-reel.schema :as schema) (|md5 :default md5-host) (js-ffi.contract :as contract)
    'cumulo-reel.comp.reel $ %{} 'FileEntry
      :defs $ {}
        'comp-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-reel (size addional-styles)
            div
              {} (:class-name css-reel) (:style addional-styles)
              <> $ str |Length: size
              space-x 8
              span $ {} (:inner-text |Reset) (:class-name css-click)
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn cumulo-reel.schema/Op $ -> Unit
                    -> Unit
                  d! $ cumulo-reel.schema/Op :reel/reset
              space-x 8
              span $ {} (:inner-text |Merge) (:class-name css-click)
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn cumulo-reel.schema/Op $ -> Unit
                    -> Unit
                  d! $ cumulo-reel.schema/Op :reel/merge
              space-x 8
              span $ {} (:inner-text |Persist) (:class-name css-click)
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn cumulo-reel.schema/Op $ -> Unit
                    -> Unit
                  d! $ cumulo-reel.schema/Op :effect/persist
          :examples $ []
          :schema $ quote $ Fn Number (Map Tag respo.schema/CssValue) (-> respo.schema/Component)
        'css-click $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-click
            {} $ |$0 $ {} (:cursor :pointer)
              :color $ hsl 200 80 80
              :font-size :12
              :text-decoration :underline
          :examples $ []
          :schema $ quote String
        'css-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reel
            {} $ |$0 $ {} (:padding 8) (:position :absolute) (:bottom 8) (:right 8) (:font-size 12)
              :color $ hsl 0 0 60
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.comp.reel
          :require
            respo.util.format :refer $ hsl
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> span button div
            respo.css :refer $ defstyle
            respo.comp.space :refer $ space-x space-y
    'cumulo-reel.core $ %{} 'FileEntry
      :defs $ {}
        'ReelOp $ %{} 'CodeEntry
          :doc "|Closed operation wrapper distinguishing reel control actions from domain operations"
          :code $ quote $ defenum ReelOp (:generics Op) (:reset) (:merge) (:domain Op)
          :examples $ []
          :schema $ quote EnumDef
        'ReelRecord $ %{} 'CodeEntry
          :doc "|Typed replay entry storing a domain operation and metadata without Dynamic"
          :code $ quote $ defstruct ReelRecord (:generics Op Sid OpId) (:op Op) (:sid Sid) (:op-id OpId) (:op-time Number)
          :examples $ []
          :schema $ quote StructDef
        'ReelState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ReelState (:generics Db) (:base Db) (:db Db)
            :records $ List $ List EdnValue
            :merged? Bool
          :examples $ []
          :schema $ quote StructDef
        'TypedReelState $ %{} 'CodeEntry
          :doc "|Pure closed-type reel state parameterized over Db, Op, Sid, and OpId for Native, JS, and WASM"
          :code $ quote $ defstruct TypedReelState (:generics Db Op Sid OpId) (:base Db) (:db Db)
            :records $ List $ cumulo-reel.core/ReelRecord Op Sid OpId
            :merged? Bool
          :examples $ []
          :schema $ quote StructDef
        'init-typed-reel $ %{} 'CodeEntry
          :doc "|Create a fresh TypedReelState initialized with base database and empty history"
          :code $ quote $ defn init-typed-reel (base)
            TypedReelState :base base :db base :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Fn Db
            -> $ TypedReelState Db Op Sid OpId
            :generics Db Op Sid OpId
        'play-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn play-records (db records updater)
            if (.empty? records) db $ let[] (op sid op-id op-time)
              .unwrap $ .get records 0
              recur (updater db op sid op-id op-time) (.rest records) updater
          :examples $ []
          :schema $ quote $ Fn Db
            List $ List RecordValue
            Fn Db RecordValue RecordValue RecordValue RecordValue (-> Db) (:features :io)
            -> Db
            :generics Db RecordValue
            :features :io
        'play-typed-records $ %{} 'CodeEntry
          :doc "|Replay typed ReelRecord list through updater without IO or Dynamic"
          :code $ quote $ defn play-typed-records (db records updater)
            play-typed-records-loop db records 0 (&list:count records) updater
          :examples $ []
          :schema $ quote $ Fn Db
            List $ ReelRecord Op Sid OpId
            Fn Db Op Sid OpId Number $ -> Db
            -> Db
            :generics Db Op Sid OpId
        'play-typed-records-loop $ %{} 'CodeEntry
          :doc "|Indexed tail-recursive helper replaying typed ReelRecord entries"
          :code $ quote $ defn play-typed-records-loop (db records idx total updater)
            if (&>= idx total) db $ let
                rec $ &list:nth records idx
                next-db $ updater db (:op rec) (:sid rec) (:op-id rec) (:op-time rec)
              recur next-db records (&+ idx 1) total updater
          :examples $ []
          :schema $ quote $ Fn Db
            List $ ReelRecord Op Sid OpId
            , Number Number
              Fn Db Op Sid OpId Number $ -> Db
              -> Db
              :generics Db Op Sid OpId
        'reel-reducer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reel-reducer (reel updater op sid op-id op-time dev?)
            let
                tag-name $ let
                    text $ trim $ format-cirru-edn op
                    parts $ split text "| "
                    first-tok $ .unwrap-or (nth parts 0) |
                    raw $ if (= first-tok |%::)
                      .unwrap-or (nth parts 2) |
                      if (= first-tok |::)
                        .unwrap-or (nth parts 1) |
                        , |
                  if
                    or (starts-with? raw |') (starts-with? raw |:)
                    to-tag $ slice raw 1
                    , :unknown
              if
                starts-with? (str tag-name) |:reel/
                if (= tag-name :reel/reset)
                  struct-with reel
                    :db $ :base reel
                    :records $ []
                  if (= tag-name :reel/merge)
                    struct-with reel
                      :base $ :db reel
                      :records $ []
                      :merged? true
                    do (println "|Unknown op:" op) reel
                let
                    to-edn-val $ fn (x)
                      fn-type $ Fn X (-> EdnValue) (:generics X)
                      match
                        edn:parse $ format-cirru-edn x
                        (:ok v) v
                        (:err _)
                          EdnValue :string $ format-cirru-edn x
                    msg-pack $ [] (to-edn-val op) (to-edn-val sid) (to-edn-val op-id) (EdnValue :number op-time)
                    next-db $ updater (:db reel) op sid op-id op-time
                  struct-with reel
                    :records $ if dev?
                      append (:records reel) msg-pack
                      :records reel
                    :db next-db
          :examples $ []
          :schema $ quote $ Fn (ReelState Db)
            Fn Db Op Sid OpId Number (-> Db) (:features :io)
            , Op Sid OpId Number Bool
              -> $ ReelState Db
              :generics Db Op Sid OpId
              :features :io
              :open :reflect
          :tests $ []
            %{} 'TestEntry (:name |resets-from-base)
              :code $ quote $ let
                  reel $ assert-type
                    ReelState :base 1 :db 2 :records ([]) :merged? false
                    ReelState Number
                  updater $ fn (db op sid op-id op-time)
                    fn-type $ Fn Number cumulo-reel.schema/Op String String Number $ -> Number
                    , db
                  op $ cumulo-reel.schema/Op :reel/reset
                  result $ reel-reducer reel updater op |s |o 0 false
                assert= 1 $ :db result
                assert= ([]) (:records result)
            %{} 'TestEntry (:name |updates-struct-reel)
              :code $ quote $ let
                  reel $ assert-type
                    ReelState :base 1 :db 1 :records ([]) :merged? false
                    ReelState Number
                  updater $ fn (db op sid op-id op-time)
                    fn-type $ Fn Number cumulo-reel.schema/Op String String Number $ -> Number
                    inc db
                  op $ cumulo-reel.schema/Op :session/connect
                  result $ reel-reducer reel updater op |s |o 0 true
                assert= 2 $ :db result
                assert= 1 $ count $ :records result
        'reel-reducer-pure $ %{} 'CodeEntry
          :doc "|Pure closed-type reel reducer with zero IO or reflection for Native, JS, and WASM"
          :code $ quote $ defn reel-reducer-pure (reel updater action sid op-id op-time dev?)
            match action
              (:reset)
                TypedReelState :base (:base reel) :db (:base reel) :records ([]) :merged? $ :merged? reel
              (:merge)
                TypedReelState :base (:db reel) :db (:db reel) :records ([]) :merged? true
              (:domain op)
                let
                    next-db $ updater (:db reel) op sid op-id op-time
                    next-records $ if dev?
                      append (:records reel)
                        ReelRecord :op op :sid sid :op-id op-id :op-time op-time
                      :records reel
                  TypedReelState :base (:base reel) :db next-db :records next-records :merged? $ :merged? reel
          :examples $ []
          :schema $ quote $ Fn (TypedReelState Db Op Sid OpId)
            Fn Db Op Sid OpId Number $ -> Db
            ReelOp Op
            , Sid OpId Number Bool
              -> $ TypedReelState Db Op Sid OpId
              :generics Db Op Sid OpId
          :tests $ [] $ %{} 'TestEntry (:name |domain-reset-merge-and-dev-false)
            :code $ quote $ let
                reel0 $ assert-type (init-typed-reel 10) (TypedReelState Number Number String String)
                updater $ fn (db op sid op-id op-time)
                  fn-type $ Fn Number Number String String Number $ -> Number
                  &+ db op
                reel1 $ reel-reducer-pure reel0 updater (ReelOp :domain 5) |s1 |o1 100 true
                reel2 $ reel-reducer-pure reel1 updater (ReelOp :domain 7) |s1 |o2 200 false
                resetted $ reel-reducer-pure reel1 updater (ReelOp :reset) |s1 |o3 300 true
                merged $ reel-reducer-pure reel1 updater (ReelOp :merge) |s1 |o4 400 true
              assert= 15 $ :db reel1
              assert= 1 $ &list:count $ :records reel1
              assert= 22 $ :db reel2
              assert= 1 $ &list:count $ :records reel2
              assert= 10 $ :db resetted
              assert= 0 $ &list:count $ :records resetted
              assert= 15 $ :base merged
              assert= 15 $ :db merged
              assert= true $ :merged? merged
              assert= 0 $ &list:count $ :records merged
        'reel-schema $ %{} 'CodeEntry
          :doc "|兼容空 Reel 模板：base/db 为 nil，records 为空，merged? 为 false，精确类型为 ReelState<Nil>。业务数据库应直接构造带具体 base/db 的 ReelState；不能把本空模板当成 ReelState<Db>。"
          :code $ quote $ def reel-schema
            ReelState :base &unit :db &unit :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ cumulo-reel.core/ReelState Unit
        'refresh-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn refresh-reel (reel base updater)
            let
                next-base $ if (:merged? reel) (:base reel) base
                next-db $ play-records next-base (:records reel) updater
              struct-with reel (:base next-base) (:db next-db)
          :examples $ []
          :schema $ quote $ Fn (ReelState Db) Db
            Fn Db EdnValue EdnValue EdnValue EdnValue (-> Db) (:features :io)
            -> $ ReelState Db
            :generics Db
            :features :io
          :tests $ [] $ %{} 'TestEntry (:name |preserves-database-type-and-merged-base)
            :code $ quote $ let
                rec $ [] (EdnValue :number 2) (EdnValue :tag |opaque) (EdnValue :string |legacy-id) (EdnValue :number 3)
                reel $ assert-type
                  ReelState :base 1 :db 99 :records ([] rec) :merged? true
                  ReelState Number
                replay $ fn (db op sid op-id op-time)
                  fn-type $ Fn Number EdnValue EdnValue EdnValue EdnValue (-> Number) (:features :io)
                  match op
                    (:number n) (+ db n)
                    _ $ raise |Expected-number
                refreshed $ refresh-reel reel 1000 replay
              assert= 1 $ :base refreshed
              assert= 3 $ :db refreshed
              assert= (:records reel) (:records refreshed)
        'refresh-typed-reel $ %{} 'CodeEntry
          :doc "|Purely replay recorded operations onto base (or preserved merged base) on TypedReelState"
          :code $ quote $ defn refresh-typed-reel (reel base updater)
            let
                next-base $ if (:merged? reel) (:base reel) base
                next-db $ play-typed-records next-base (:records reel) updater
              TypedReelState :base next-base :db next-db :records (:records reel) :merged? $ :merged? reel
          :examples $ []
          :schema $ quote $ Fn (TypedReelState Db Op Sid OpId) Db
            Fn Db Op Sid OpId Number $ -> Db
            -> $ TypedReelState Db Op Sid OpId
            :generics Db Op Sid OpId
          :tests $ [] $ %{} 'TestEntry (:name |replays-typed-records)
            :code $ quote $ let
                reel0 $ assert-type (init-typed-reel 1) (TypedReelState Number Number String String)
                updater $ fn (db op sid op-id op-time)
                  fn-type $ Fn Number Number String String Number $ -> Number
                  &+ db op
                reel1 $ reel-reducer-pure reel0 updater (ReelOp :domain 4) |s1 |o1 10 true
                refreshed $ refresh-typed-reel reel1 100 updater
                merged $ reel-reducer-pure reel1 updater (ReelOp :merge) |s1 |o2 20 true
                merged-one $ reel-reducer-pure merged updater (ReelOp :domain 3) |s1 |o3 30 true
                refreshed-merged $ refresh-typed-reel merged-one 1000 updater
              assert= 100 $ :base refreshed
              assert= 104 $ :db refreshed
              assert= 5 $ :base refreshed-merged
              assert= 8 $ :db refreshed-merged
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.core
    'cumulo-reel.partition $ %{} 'FileEntry
      :defs $ {}
        'DiffBudget $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DiffBudget
            :max-visited $ Option Number
            :max-emitted $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'DiffStats $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DiffStats (:emitted Number)
          :examples $ []
          :schema $ quote StructDef
        'PartitionAction $ %{} 'CodeEntry
          :doc "|One transport action for a connection: drop a revoked partition, or send its snapshot or delta chain."
          :code $ quote $ defenum PartitionAction (:generics K V) (:drop K)
            :snapshot $ cumulo-reel.partition/PartitionState K V
            :deltas (cumulo-reel.partition/PartitionState K V) (List cumulo-reel.partition/PartitionDelta)
          :examples $ []
          :schema $ quote EnumDef
        'PartitionAdvance $ %{} 'CodeEntry
          :doc "|Outcome of projecting a new partition view: no change, one retained delta, or a reset that forces snapshots."
          :code $ quote $ defenum PartitionAdvance (:unchanged) (:delta cumulo-reel.partition/PartitionDelta cumulo-reel.partition/DiffStats) (:reset cumulo-reel.partition/DiffStats)
          :examples $ []
          :schema $ quote EnumDef
        'PartitionApplyCursor $ %{} 'CodeEntry
          :doc "|内部 patch 链累积状态：revision 保持 Number，view 在整条链完成后才交给业务 decoder 校验。"
          :code $ quote $ defenum PartitionApplyCursor (:ready Number edn-diff/TwigVal) (:failed String)
          :examples $ []
          :schema $ quote EnumDef
        'PartitionDelta $ %{} 'CodeEntry
          :doc "|One retained diff step of a partition, computed once and reused for every subscriber at its base revision."
          :code $ quote $ defstruct PartitionDelta (:base Number) (:revision Number)
            :changes $ List edn-diff/TwigChange
          :examples $ []
          :schema $ quote StructDef
        'PartitionProgress $ %{} 'CodeEntry
          :doc "|Per-connection progress for one subscribed partition: acknowledged revision plus at most one unacknowledged send."
          :code $ quote $ defstruct PartitionProgress (:epoch Number) (:acked Number)
            :in-flight $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'PartitionSendPlan $ %{} 'CodeEntry
          :doc "|What one subscriber needs next: nothing, a full snapshot, or the retained contiguous delta chain from its acknowledged revision."
          :code $ quote $ defenum PartitionSendPlan (:idle) (:snapshot)
            :deltas $ List cumulo-reel.partition/PartitionDelta
          :examples $ []
          :schema $ quote EnumDef
        'PartitionSlot $ %{} 'CodeEntry
          :doc "|Client cache of one subscribed partition: lineage epoch, applied revision and validated view."
          :code $ quote $ defstruct PartitionSlot (:generics V) (:epoch Number) (:revision Number) (:view V)
          :examples $ []
          :schema $ quote StructDef
        'PartitionState $ %{} 'CodeEntry
          :doc "|Server-owned hot state of one partition. epoch changes whenever revisions restart, so old acknowledgements never match a new lineage."
          :code $ quote $ defstruct PartitionState (:generics K V) (:key K) (:epoch Number) (:revision Number) (:view V)
            :history $ List cumulo-reel.partition/PartitionDelta
          :examples $ []
          :schema $ quote StructDef
        'PartitionStep $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct PartitionStep (:generics K V)
            :state $ cumulo-reel.partition/PartitionState K V
            :advance cumulo-reel.partition/PartitionAdvance
          :examples $ []
          :schema $ quote StructDef
        'ack-partition-progress $ %{} 'CodeEntry
          :doc "|Advance the baseline only for the matching epoch and pending revision; stale, duplicate, and reordered ACKs are ignored."
          :code $ quote $ defn ack-partition-progress (progress epoch revision)
            match (:in-flight progress)
              (:some pending)
                if
                  and
                    = epoch $ :epoch progress
                    = revision pending
                  struct-with progress (:acked revision) (:in-flight None)
                  , progress
              (:none) progress
          :examples $ []
          :schema $ quote $ Fn PartitionProgress Number Number (-> PartitionProgress)
          :tests $ [] $ %{} 'TestEntry (:name |single-pending-send-and-stale-acks)
            :code $ quote $ let
                s1 $ new-partition |lobby 7 $ test-view ([] |a)
                sent $ mark-partition-sent s1 None
                s2 $ :state $ advance-partition s1
                  test-view $ [] |b
                  , test-budget 8 64
                wrong-epoch $ ack-partition-progress sent 6 1
                wrong-revision $ ack-partition-progress sent 7 2
                acked $ ack-partition-progress sent 7 1
              assert= (Some 1) (:in-flight sent)
              assert= (PartitionSendPlan :idle)
                plan-partition-send s2 $ Some sent
              assert= sent wrong-epoch
              assert= sent wrong-revision
              assert= 1 $ :acked acked
              assert= None $ :in-flight acked
              assert= acked $ ack-partition-progress acked 7 1
              assert=
                PartitionSendPlan :deltas $ :history s2
                plan-partition-send s2 $ Some acked
              assert= 0 $ :acked $ release-partition-send sent
              assert= None $ :in-flight $ release-partition-send sent
            :tags $ #{} :partition
        'advance-partition $ %{} 'CodeEntry
          :doc "|Diff the retained view against a new projection exactly once. Budget or operation overflow resets history instead of emitting a partial patch."
          :code $ quote $ defn advance-partition (state view budget history-limit operation-limit)
            let
                changes $ edn-diff/diff-twig-val (:view state) view
                emitted $ .len changes
                stats $ DiffStats :emitted emitted
                max-emitted $ :max-emitted budget
                exceeds-budget? $ match max-emitted
                  (:some limit) (> emitted limit)
                  (:none) false
              cond
                  empty? changes
                  PartitionStep :state state :advance $ PartitionAdvance :unchanged
                (or exceeds-budget? (> emitted operation-limit))
                  reset-step state view stats
                true $ let
                    next-revision $ inc $ :revision state
                    delta $ PartitionDelta :base (:revision state) :revision next-revision :changes changes
                  PartitionStep :state
                    struct-with state (:revision next-revision) (:view view)
                      :history $ trim-history
                        conj (:history state) delta
                        , history-limit
                    , :advance $ PartitionAdvance :delta delta stats
          :examples $ []
          :schema $ quote $ Fn (PartitionState K edn-diff/TwigVal) edn-diff/TwigVal DiffBudget Number Number
            -> $ PartitionStep K edn-diff/TwigVal
            :generics K
          :tests $ []
            %{} 'TestEntry (:name |unchanged-view-keeps-revision)
              :code $ quote $ let
                  state $ new-partition |lobby 7 $ test-view ([] |a |b)
                  step $ advance-partition state
                    test-view $ [] |a |b
                    , test-budget 8 64
                assert= (PartitionAdvance :unchanged) (:advance step)
                assert= 1 $ :revision $ :state step
                assert= 0 $ count $ :history (:state step)
              :tags $ #{} :partition
            %{} 'TestEntry (:name |one-delta-serves-every-subscriber)
              :code $ quote $ let
                  state $ new-partition |lobby 7 $ test-view ([] |a |b)
                  step $ advance-partition state
                    test-view $ [] |a |c
                    , test-budget 8 64
                  next-state $ :state step
                  progress $ PartitionProgress :epoch 7 :acked 1 :in-flight None
                  plans $ map (range 5)
                    fn (_idx)
                      fn-type $ Fn Number $ -> PartitionSendPlan
                      plan-partition-send next-state $ Some progress
                match (:advance step)
                  (:delta delta _stats)
                    do
                      assert= 1 $ :base delta
                      assert= 2 $ :revision delta
                      assert= 1 $ count $ :history next-state
                      assert= 1 $ count $ distinct plans
                      assert=
                        Some $ PartitionSendPlan :deltas $ [] delta
                        first plans
                  _ $ raise |Expected-one-delta
              :tags $ #{} :partition
            %{} 'TestEntry (:name |operation-overflow-resets-history)
              :code $ quote $ let
                  s1 $ new-partition |lobby 7 $ test-view ([] |a)
                  s2 $ :state $ advance-partition s1
                    test-view $ [] |b
                    , test-budget 8 64
                  step $ advance-partition s2
                    test-view $ [] |x |y |z
                    , test-budget 8 0
                  s3 $ :state step
                match (:advance step)
                  (:reset _stats)
                    do
                      assert= 3 $ :revision s3
                      assert= 0 $ count $ :history s3
                      assert= (PartitionSendPlan :snapshot)
                        plan-partition-send s3 $ Some $ PartitionProgress :epoch 7 :acked 2 :in-flight None
                  _ $ raise |Expected-reset
              :tags $ #{} :partition
        'apply-partition-deltas $ %{} 'CodeEntry
          :doc "|Apply a delta chain atomically: epoch and every base revision must match and decode-view must accept the final view, otherwise the cached slot is left untouched."
          :code $ quote $ defn apply-partition-deltas (slot epoch deltas decode-view)
            if
              not= epoch $ :epoch slot
              Result :err $ str "|Partition epoch mismatch: " epoch "| vs " $ :epoch slot
              let
                  applied $ .foldl deltas
                    PartitionApplyCursor :ready (:revision slot) (:view slot)
                    fn (acc delta)
                      fn-type $ Fn PartitionApplyCursor PartitionDelta $ -> PartitionApplyCursor
                      match acc
                        (:failed _) acc
                        (:ready revision view)
                          if
                            not= revision $ :base delta
                            PartitionApplyCursor :failed $ str "|Partition base mismatch: " (:base delta) "| vs " revision
                            match
                              edn-diff/try-patch-twig-val view $ :changes delta
                              (:ok next-view)
                                PartitionApplyCursor :ready (:revision delta) next-view
                              (:err error)
                                PartitionApplyCursor :failed $ edn-diff/twig-patch-error-message error
                match applied
                  (:failed detail) (Result :err detail)
                  (:ready revision view)
                    match (decode-view view)
                      (:ok typed)
                        Result :ok $ PartitionSlot :epoch epoch :revision revision :view typed
                      (:err detail) (Result :err detail)
          :examples $ []
          :schema $ quote $ Fn (PartitionSlot edn-diff/TwigVal) Number (List PartitionDelta)
            Fn edn-diff/TwigVal $ -> $ Result V String
            -> $ Result (PartitionSlot V) String
            :generics V
          :tests $ []
            %{} 'TestEntry (:name |atomic-chain-application)
              :code $ quote $ let
                  v1 $ test-view $ [] |a |b
                  s1 $ new-partition |lobby 7 v1
                  s2 $ :state $ advance-partition s1
                    test-view $ [] |a |c
                    , test-budget 8 64
                  s3 $ :state $ advance-partition s2
                    test-view $ [] |d |c |e
                    , test-budget 8 64
                  slot $ PartitionSlot :epoch 7 :revision 1 :view v1
                match
                  apply-partition-deltas slot 7 (:history s3) decode-test-view
                  (:ok actual)
                    do
                      assert= 7 $ :epoch actual
                      assert= 3 $ :revision actual
                      assert= true $ edn-diff/twig-val= (:view s3) (:view actual)
                  (:err detail) (raise detail)
                assert= true $ match
                  apply-partition-deltas slot 8 (:history s3) decode-test-view
                  (:err detail) (includes? detail |epoch)
                  _ false
                assert= true $ match
                  apply-partition-deltas slot 7
                    slice (:history s3) 1 $ Some 2
                    , decode-test-view
                  (:err detail) (includes? detail |base)
                  _ false
                assert= true $ match
                  apply-partition-deltas slot 7 (:history s3)
                    fn (_value)
                      fn-type $ Fn edn-diff/TwigVal $ -> (Result edn-diff/TwigVal String)
                      Result :err |rejected-by-decoder
                  (:err detail) (includes? detail |rejected-by-decoder)
                  _ false
              :tags $ #{} :partition
            %{} 'TestEntry (:name |late-failure-and-final-only-decode)
              :code $ quote $ let
                  v1 $ test-view $ [] |a |b
                  s1 $ new-partition |lobby 7 v1
                  s2 $ :state $ advance-partition s1
                    test-view $ [] |a |c
                    , test-budget 8 64
                  s3 $ :state $ advance-partition s2
                    test-view $ [] |d |c |e
                    , test-budget 8 64
                  slot $ PartitionSlot :epoch 7 :revision 1 :view v1
                  *decodes $ ref 0
                  decode $ fn (value)
                    fn-type $ Fn edn-diff/TwigVal $ -> (Result edn-diff/TwigVal String)
                    reset! *decodes $ inc @*decodes
                    decode-test-view value
                  bad-chain $ []
                    .unwrap $ nth (:history s3) 0
                    struct-with
                      .unwrap $ nth (:history s3) 1
                      :base 99
                assert= true $ match (apply-partition-deltas slot 7 bad-chain decode)
                  (:err detail) (includes? detail |base)
                  _ false
                assert= 0 @*decodes
                assert= 1 $ :revision slot
                assert= v1 $ :view slot
                match
                  apply-partition-deltas slot 7 (:history s3) decode
                  (:ok actual)
                    do
                      assert= 7 $ :epoch actual
                      assert= 3 $ :revision actual
                      assert= true $ edn-diff/twig-val= (:view s3) (:view actual)
                  (:err detail) (raise detail)
                assert= 1 @*decodes
                assert= (Result :ok slot)
                  apply-partition-deltas slot 7
                    slice (:history s3) 0 $ Some 0
                    , decode
                assert= 2 @*decodes
              :tags $ #{} :partition
        'connection-actions $ %{} 'CodeEntry
          :doc "|Plan one connection's transport work: drops for partitions it may no longer see, then snapshots or retained delta chains for authorized partitions."
          :code $ quote $ defn connection-actions (partitions progress desired)
            let
                drops $ .foldl (map-entries progress)
                  assert-type ([])
                    List $ PartitionAction K V
                  fn (acc entry)
                    fn-type $ Fn
                      List $ PartitionAction K V
                      MapEntry K PartitionProgress
                      -> $ List $ PartitionAction K V
                    if
                      includes? desired $ :key entry
                      , acc $ conj acc $ PartitionAction :drop (:key entry)
                sends $ assert-type
                  .foldl (.to-list desired)
                    assert-type ([])
                      List $ PartitionAction K V
                    fn (acc key)
                      fn-type $ Fn
                        List $ PartitionAction K V
                        , K $ ->
                          List $ PartitionAction K V
                      match (get partitions key)
                        (:none) acc
                        (:some state)
                          let
                              progress-option $ get progress key
                            match (plan-partition-send state progress-option)
                              (:idle) acc
                              (:snapshot)
                                conj acc $ PartitionAction :snapshot state
                              (:deltas deltas)
                                conj acc $ PartitionAction :deltas state deltas
                  List $ PartitionAction K V
              .concat drops sends
          :examples $ []
          :schema $ quote $ Fn
            Map K $ PartitionState K V
            Map K PartitionProgress
            Set K
            -> $ List $ PartitionAction K V
            :generics K V
          :tests $ [] $ %{} 'TestEntry (:name |drops-revoked-and-plans-authorized)
            :code $ quote $ let
                lobby $ new-partition |lobby 7 $ test-view ([] |a)
                lobby2 $ :state $ advance-partition lobby
                  test-view $ [] |b
                  , test-budget 8 64
                partitions $ assert-type
                  {} $ |lobby lobby2
                  Map String $ PartitionState String edn-diff/TwigVal
                acked $ PartitionProgress :epoch 7 :acked 1 :in-flight None
                progress $ assert-type
                  {} (|lobby acked) (|board/gone acked)
                  Map String PartitionProgress
                no-progress $ assert-type ({}) (Map String PartitionProgress)
                actions $ connection-actions partitions progress $ #{} |lobby |user/u1
              assert= 2 $ count actions
              assert= true $ includes? actions $ PartitionAction :drop |board/gone
              assert= true $ includes? actions $ PartitionAction :deltas lobby2 (:history lobby2)
              assert=
                [] $ PartitionAction :snapshot lobby2
                connection-actions partitions no-progress $ #{} |lobby
            :tags $ #{} :partition
        'decode-test-view $ %{} 'CodeEntry
          :doc "|View decoder used by partition engine tests; applications pass their own nominal decoder to apply-partition-deltas."
          :code $ quote $ defn decode-test-view (value)
            match value
              (:map _entries) (Result :ok value)
              _ $ Result :err |Expected-TwigVal-map
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result edn-diff/TwigVal String
        'delta-chain $ %{} 'CodeEntry
          :doc "|Return the complete retained chain from an acknowledged revision to the current revision, or none when any link was trimmed or reset."
          :code $ quote $ defn delta-chain (history from to)
            match
              find-index history $ fn (delta)
                fn-type $ Fn PartitionDelta $ -> Bool
                = from $ :base delta
              (:none) None
              (:some index)
                let
                    chain $ .slice history index None
                  match (last chain)
                    (:some tail)
                      if
                        = to $ :revision tail
                        Some chain
                        , None
                    (:none) None
          :examples $ []
          :schema $ quote $ Fn (List PartitionDelta) Number Number
            -> $ Option $ List PartitionDelta
          :tests $ [] $ %{} 'TestEntry (:name |replayed-chain-converges)
            :code $ quote $ let
                v1 $ test-view $ [] |a |b
                s1 $ new-partition |lobby 7 v1
                s2 $ :state $ advance-partition s1
                  test-view $ [] |a |c
                  , test-budget 8 64
                s3 $ :state $ advance-partition s2
                  test-view $ [] |d |c |e
                  , test-budget 8 64
              match
                delta-chain (:history s3) 1 3
                (:some chain)
                  let
                      replayed $ .foldl chain v1 $ fn (acc delta)
                        fn-type $ Fn edn-diff/TwigVal PartitionDelta $ -> edn-diff/TwigVal
                        match
                          edn-diff/try-patch-twig-val acc $ :changes delta
                          (:ok next) next
                          (:err error)
                            raise $ str |Patch-failed: $ edn-diff/twig-patch-error-message error
                    assert= true $ edn-diff/twig-val= (:view s3) replayed
                    assert= None $ delta-chain (:history s3) 5 3
                (:none) (raise |Expected-complete-chain)
            :tags $ #{} :partition
        'mark-partition-sent $ %{} 'CodeEntry
          :doc "|Record one accepted send of the current revision. The acknowledged baseline only moves when the matching ACK arrives."
          :code $ quote $ defn mark-partition-sent (state progress-option)
            let
                acked $ match progress-option
                  (:some progress)
                    if
                      = (:epoch progress) (:epoch state)
                      :acked progress
                      , 0
                  (:none) 0
              PartitionProgress :epoch (:epoch state) :acked acked :in-flight $ Some $ :revision state
          :examples $ []
          :schema $ quote $ Fn (PartitionState K V) (Option PartitionProgress) (-> PartitionProgress) (:generics K V)
        'new-partition $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn new-partition (key epoch view)
            PartitionState :key key :epoch epoch :revision 1 :view view :history $ []
          :examples $ []
          :schema $ quote $ Fn K Number V
            -> $ PartitionState K V
            :generics K V
        'plan-partition-send $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn plan-partition-send (state progress-option)
            match progress-option
              (:none) (PartitionSendPlan :snapshot)
              (:some progress)
                cond
                    .some? $ :in-flight progress
                    PartitionSendPlan :idle
                  (not= (:epoch progress) (:epoch state))
                    PartitionSendPlan :snapshot
                  (= (:acked progress) (:revision state))
                    PartitionSendPlan :idle
                  true $ match
                    delta-chain (:history state) (:acked progress) (:revision state)
                    (:some deltas) (PartitionSendPlan :deltas deltas)
                    (:none) (PartitionSendPlan :snapshot)
          :examples $ []
          :schema $ quote $ Fn (PartitionState K V) (Option PartitionProgress) (-> PartitionSendPlan) (:generics K V)
          :tests $ []
            %{} 'TestEntry (:name |trimmed-history-falls-back-to-snapshot)
              :code $ quote $ let
                  s1 $ new-partition |lobby 7 $ test-view ([] |a)
                  s2 $ :state $ advance-partition s1
                    test-view $ [] |b
                    , test-budget 2 64
                  s3 $ :state $ advance-partition s2
                    test-view $ [] |c
                    , test-budget 2 64
                  s4 $ :state $ advance-partition s3
                    test-view $ [] |d
                    , test-budget 2 64
                  at $ fn (acked)
                    fn-type $ Fn Number $ -> PartitionSendPlan
                    plan-partition-send s4 $ Some $ PartitionProgress :epoch 7 :acked acked :in-flight None
                assert= 4 $ :revision s4
                assert= 2 $ count $ :history s4
                assert= (PartitionSendPlan :snapshot) (at 1)
                assert=
                  PartitionSendPlan :deltas $ :history s4
                  at 2
                assert= (PartitionSendPlan :idle) (at 4)
                assert= (PartitionSendPlan :snapshot) (at 9)
                assert= (PartitionSendPlan :snapshot) (plan-partition-send s4 None)
              :tags $ #{} :partition
            %{} 'TestEntry (:name |epoch-change-forces-snapshot)
              :code $ quote $ let
                  state $ new-partition |lobby 8 $ test-view ([] |a)
                  stale $ PartitionProgress :epoch 7 :acked 1 :in-flight None
                assert= (PartitionSendPlan :snapshot)
                  plan-partition-send state $ Some stale
                assert= 0 $ :acked $ mark-partition-sent state (Some stale)
              :tags $ #{} :partition
        'release-partition-send $ %{} 'CodeEntry
          :doc "|Forget a send that the transport did not accept or whose ACK may be lost, keeping the acknowledged baseline."
          :code $ quote $ defn release-partition-send (progress)
            struct-with progress $ :in-flight None
          :examples $ []
          :schema $ quote $ Fn PartitionProgress (-> PartitionProgress)
        'reset-step $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reset-step (state view stats)
            PartitionStep :state
              struct-with state
                :revision $ inc $ :revision state
                :view view
                :history $ []
              , :advance $ PartitionAdvance :reset stats
          :examples $ []
          :schema $ quote $ Fn (PartitionState K V) V DiffStats
            -> $ PartitionStep K V
            :generics K V
        'struct-tree-input $ %{} 'CodeEntry
          :doc "|Recursively turn untrusted struct trees, including struct payloads inside nominal enums, into maps so try-decode-map-as can validate them against a nominal schema."
          :code $ quote $ defn struct-tree-input (value)
            match (try-struct->map value)
              (:some fields) (struct-tree-input fields)
              (:none)
                if (enum? value)
                  .foldl
                    range 1 $ &enum:count value
                    , value $ fn (acc idx)
                      fn-type $ Fn Dynamic Number (-> Dynamic) (:open :decode)
                      &enum:assoc acc idx $ struct-tree-input $ &enum:nth value idx
                  match
                    try-decode-map-as value $ Map Dynamic Dynamic
                    (:ok map-value)
                      filter-map-kv map-value $ fn (key item)
                        fn-type $ Fn Dynamic Dynamic
                          -> $ MapEntryDecision Dynamic Dynamic
                          :open :decode
                        MapEntryDecision :keep key $ struct-tree-input item
                    (:err _)
                      match
                        try-decode-map-as value $ List Dynamic
                        (:ok list-value) (map list-value struct-tree-input)
                        (:err _) value
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> Dynamic) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |structs-become-maps)
            :code $ quote $ let
                progress $ PartitionProgress :epoch 7 :acked 1 :in-flight $ Some 2
                input $ struct-tree-input progress
              assert= true $ map? input
              assert= (Result :ok progress) (try-decode-map-as input 'cumulo-reel.partition/PartitionProgress)
            :tags $ #{} :partition
        'test-budget $ %{} 'CodeEntry
          :doc "|Generous deterministic budget used by partition engine tests."
          :code $ quote $ def test-budget
            DiffBudget :max-visited (Some 10000) :max-emitted $ Some 10000
          :examples $ []
          :schema $ quote DiffBudget
        'test-view $ %{} 'CodeEntry
          :doc "|Deterministic keyed view used by partition engine tests: different labels give different views."
          :code $ quote $ defn test-view (labels)
            edn-diff/TwigVal :map $ .foldl labels
              assert-type ([]) (List edn-diff/TwigEntry)
              fn (acc label)
                fn-type $ Fn (List edn-diff/TwigEntry) String $ -> (List edn-diff/TwigEntry)
                conj acc $ edn-diff/twig-entry-str label $ edn-diff/TwigVal :string (str |item- label)
          :examples $ []
          :schema $ quote $ Fn (List String) (-> edn-diff/TwigVal)
        'trim-history $ %{} 'CodeEntry
          :doc "|Keep only the newest deltas; subscribers older than the retained chain receive a snapshot."
          :code $ quote $ defn trim-history (history limit)
            let
                size $ .len history
              if (> size limit)
                .slice history (- size limit) None
                , history
          :examples $ []
          :schema $ quote $ Fn (List PartitionDelta) Number
            -> $ List PartitionDelta
      :ns $ %{} 'NsEntry
        :doc "|Pure partition synchronization: one bounded diff per partition revision shared by every subscriber, epoch-scoped ACK progress, per-connection send planning, and atomic client-side delta application. Key and view types are generic."
        :code $ quote $ ns cumulo-reel.partition
          :require $ recollect.edn-diff :as edn-diff
    'cumulo-reel.realtime $ %{} 'FileEntry
      :defs $ {}
        'CredentialsPair $ %{} 'CodeEntry (:doc "|Decoded username and password pair")
          :code $ quote $ defstruct CredentialsPair (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'MessageRecord $ %{} 'CodeEntry (:doc "|Transient session feedback notification record")
          :code $ quote $ defstruct MessageRecord (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'RouterState $ %{} 'CodeEntry (:doc "|Session client route state")
          :code $ quote $ defstruct RouterState (:name Tag)
            :data $ Option String
            :title $ Option String
          :examples $ []
          :schema $ quote StructDef
        'SessionRecord $ %{} 'CodeEntry (:doc "|Connected client session record")
          :code $ quote $ defstruct SessionRecord (:id Number)
            :user-id $ Option String
            :nickname $ Option String
            :router cumulo-reel.realtime/RouterState
            :messages $ Map String cumulo-reel.realtime/MessageRecord
          :examples $ []
          :schema $ quote StructDef
        'UserRecord $ %{} 'CodeEntry (:doc "|Persisted user account record")
          :code $ quote $ defstruct UserRecord (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
            :password String
          :examples $ []
          :schema $ quote StructDef
        'default-router $ %{} 'CodeEntry (:doc "|Default initial router state")
          :code $ quote $ defn default-router () (RouterState :name :home :data None :title None)
          :examples $ []
          :schema $ quote $ Fn (-> RouterState)
          :tests $ [] $ %{} 'TestEntry (:name |default)
            :code $ quote $ assert=
              :name $ default-router
              , :home
        'empty-session $ %{} 'CodeEntry
          :doc "|Construct fresh disconnected SessionRecord for sid"
          :code $ quote $ defn empty-session (sid)
            SessionRecord :id sid :user-id None :nickname None :router (default-router) :messages $ {}
          :examples $ []
          :schema $ quote $ Fn Number (-> SessionRecord)
          :tests $ [] $ %{} 'TestEntry (:name |default)
            :code $ quote $ let
                s $ empty-session 7
              assert= (:id s) 7
              assert= (:user-id s) None
        'find-user-by-name $ %{} 'CodeEntry (:doc "|Find UserRecord matching username")
          :code $ quote $ defn find-user-by-name (users username)
            &map:fold-kv users None $ fn (acc _k user)
              match acc
                (:some _) acc
                (:none)
                  if
                    &= (:name user) username
                    Some user
                    , None
          :examples $ []
          :schema $ quote $ Fn (Map String UserRecord) String
            -> $ Option UserRecord
          :tests $ [] $ %{} 'TestEntry (:name |lookup)
            :code $ quote $ let
                u $ UserRecord :id |u1 :name |ada :nickname None :avatar None :password |pw
                users $ {} $ |u1 u
              assert= (find-user-by-name users |ada) (Some u)
              assert= (find-user-by-name users |bob) None
        'project-members $ %{} 'CodeEntry
          :doc "|Project connected sessions map sid -> Option username"
          :code $ quote $ defn project-members (sessions users)
            &map:fold-kv sessions ({})
              fn (acc sid sess)
                let
                    uname $ match (:user-id sess)
                      (:none) None
                      (:some uid)
                        match (&map:get users uid)
                          (:none) None
                          (:some u)
                            Some $ :name u
                  assoc acc sid uname
          :examples $ []
          :schema $ quote $ Fn (Map Number SessionRecord) (Map String UserRecord)
            -> $ Map Number $ Option String
          :tests $ [] $ %{} 'TestEntry (:name |projection)
            :code $ quote $ let
                u $ UserRecord :id |u1 :name |ada :nickname None :avatar None :password |pw
                users $ {} $ |u1 u
                s1 $ empty-session 1
                s2 $ SessionRecord :id 2 :user-id (Some |u1) :nickname (Some |Ada) :router (default-router) :messages $ {}
                sessions $ {} (1 s1) (2 s2)
              assert= (project-members sessions users)
                {} (1 None)
                  2 $ Some |ada
        'twig-message $ %{} 'CodeEntry (:doc "|Encode MessageRecord into TwigVal")
          :code $ quote $ defn twig-message (m)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id m
              edn-diff/twig-entry-tag |text $ edn-diff/TwigVal :string $ :text m
          :examples $ []
          :schema $ quote $ Fn MessageRecord (-> edn-diff/TwigVal)
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ assert=
              twig-message $ MessageRecord :id |m1 :text |hello
              edn-diff/TwigVal :map $ []
                edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string |m1
                edn-diff/twig-entry-tag |text $ edn-diff/TwigVal :string |hello
        'twig-messages-map $ %{} 'CodeEntry (:doc "|Encode Map String MessageRecord into TwigVal")
          :code $ quote $ defn twig-messages-map (m)
            edn-diff/TwigVal :map $ &map:fold-kv m ([])
              fn (acc k msg)
                append acc $ edn-diff/twig-entry-str k $ twig-message msg
          :examples $ []
          :schema $ quote $ Fn (Map String MessageRecord) (-> edn-diff/TwigVal)
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ assert=
              twig-messages-map $ {} $ |m1 (MessageRecord :id |m1 :text |hi)
              edn-diff/TwigVal :map $ [] $ edn-diff/twig-entry-str |m1
                twig-message $ MessageRecord :id |m1 :text |hi
        'twig-profile-map $ %{} 'CodeEntry
          :doc "|Encode Map Number (Option String) profile map into TwigVal"
          :code $ quote $ defn twig-profile-map (m)
            edn-diff/TwigVal :map $ &map:fold-kv m ([])
              fn (acc sid uname?)
                append acc $ edn-diff/twig-entry-num sid $ edn-diff/twig-opt-str uname?
          :examples $ []
          :schema $ quote $ Fn
            Map Number $ Option String
            -> edn-diff/TwigVal
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ do
              let
                  m0 $ assert-type ({})
                    Map Number $ Option String
                  m-none $ assoc m0 1 None
                  m-some $ assoc m0 2 $ Some |ada
                assert= (twig-profile-map m-none)
                  edn-diff/TwigVal :map $ [] $ edn-diff/twig-entry-num 1 (edn-diff/TwigVal :nil)
                assert= (twig-profile-map m-some)
                  edn-diff/TwigVal :map $ [] $ edn-diff/twig-entry-num 2 (edn-diff/TwigVal :string |ada)
        'twig-router-state $ %{} 'CodeEntry
          :doc "|Encode RouterState into TwigVal using explicit route-name-str (avoids tag reflection)"
          :code $ quote $ defn twig-router-state (r route-name-str)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :tag route-name-str
              edn-diff/twig-entry-tag |data $ edn-diff/twig-opt-str $ :data r
              edn-diff/twig-entry-tag |title $ edn-diff/twig-opt-str $ :title r
          :examples $ []
          :schema $ quote $ Fn RouterState String (-> edn-diff/TwigVal)
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ assert=
              twig-router-state (default-router) |home
              edn-diff/TwigVal :map $ []
                edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :tag |home
                edn-diff/twig-entry-tag |data $ edn-diff/TwigVal :nil
                edn-diff/twig-entry-tag |title $ edn-diff/TwigVal :nil
        'twig-session $ %{} 'CodeEntry
          :doc "|Encode SessionRecord into TwigVal using explicit route-name-str"
          :code $ quote $ defn twig-session (s route-name-str)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :number $ :id s
              edn-diff/twig-entry-tag |user-id $ edn-diff/twig-opt-str $ :user-id s
              edn-diff/twig-entry-tag |nickname $ edn-diff/twig-opt-str $ :nickname s
              edn-diff/twig-entry-tag |router $ twig-router-state (:router s) route-name-str
              edn-diff/twig-entry-tag |messages $ twig-messages-map $ :messages s
          :examples $ []
          :schema $ quote $ Fn SessionRecord String (-> edn-diff/TwigVal)
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ let
                tw $ twig-session (empty-session 9) |home
              assert= tw $ edn-diff/TwigVal :map $ []
                edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :number 9
                edn-diff/twig-entry-tag |user-id $ edn-diff/TwigVal :nil
                edn-diff/twig-entry-tag |nickname $ edn-diff/TwigVal :nil
                edn-diff/twig-entry-tag |router $ twig-router-state (default-router) |home
                edn-diff/twig-entry-tag |messages $ edn-diff/TwigVal :map $ []
        'twig-user-view $ %{} 'CodeEntry
          :doc "|Encode UserRecord public projection (excluding password)"
          :code $ quote $ defn twig-user-view (u)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id u
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :string $ :name u
              edn-diff/twig-entry-tag |nickname $ edn-diff/twig-opt-str $ :nickname u
              edn-diff/twig-entry-tag |avatar $ edn-diff/twig-opt-str $ :avatar u
          :examples $ []
          :schema $ quote $ Fn UserRecord (-> edn-diff/TwigVal)
          :tests $ [] $ %{} 'TestEntry (:name |basic)
            :code $ quote $ let
                u $ UserRecord :id |u1 :name |ada :nickname (Some |Ada) :avatar None :password |secret
              assert= (twig-user-view u)
                edn-diff/TwigVal :map $ []
                  edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string |u1
                  edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :string |ada
                  edn-diff/twig-entry-tag |nickname $ edn-diff/TwigVal :string |Ada
                  edn-diff/twig-entry-tag |avatar $ edn-diff/TwigVal :nil
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.realtime
          :require $ recollect.edn-diff :as edn-diff
    'cumulo-reel.schema $ %{} 'FileEntry
      :defs $ {}
        'ClientStore $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientStore (:session cumulo-reel.schema/Session) (:router cumulo-reel.schema/Router) (:logged-in? Bool) (:color String) (:count Number) (:reel-length Number)
            :name $ Option String
            :user $ Option cumulo-reel.schema/ClientUser
          :examples $ []
          :schema $ quote StructDef
        'ClientUser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientUser (:name String) (:id String) (:nickname String)
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'Database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Database
            :sessions $ Map Number Session
            :users $ Map String User
            :pages $ Map Tag EdnValue
          :examples $ []
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:session/connect) (:session/disconnect) (:session/remove-message String) (:user/log-in String String) (:user/sign-up String String) (:user/log-out) (:router/change Tag) (:effect/persist) (:effect/ping) (:effect/pong) (:effect/connect) (:reel/reset) (:reel/merge)
            :states (List respo.schema/CoordKey) respo.schema/StateValue
          :examples $ []
          :schema $ quote EnumDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag) (:title String) (:data EdnValue)
            :router $ Option cumulo-reel.schema/Router
          :examples $ []
          :schema $ quote StructDef
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session
            :user-id $ Option String
            :id $ Option Number
            :nickname $ Option String
            :router cumulo-reel.schema/Router
            :messages $ Map String cumulo-reel.schema/Message
          :examples $ []
          :schema $ quote StructDef
        'SiteConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SiteConfig (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:name String) (:id String) (:nickname String)
            :avatar $ Option String
            :password String
          :examples $ []
          :schema $ quote StructDef
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Database :sessions ({}) :users ({}) :pages $ {}
          :examples $ []
          :schema $ quote Database
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            Router :name :home :title | :data
              EdnValue :map $ {}
              , :router None
          :examples $ []
          :schema $ quote Router
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            Session :user-id None :id None :nickname None :router
              Router :name :home :title | :data (EdnValue :nil) :router None
              , :messages $ {}
          :examples $ []
          :schema $ quote Session
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            User :name | :id | :nickname | :avatar None :password |
          :examples $ []
          :schema $ quote User
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.schema
          :require $ respo.schema :as respo.schema
    'cumulo-reel.style $ %{} 'FileEntry
      :defs $ {}
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            {} (:text-decoration :underline) (:cursor :pointer)
              :color $ hsl 240 80 80
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'merge-styles $ %{} 'CodeEntry
          :doc "|Combines heterogeneous Respo style maps at the rendering boundary."
          :code $ quote $ defmacro merge-styles (x0 & xs)
            foldl xs x0 $ fn (acc item)
              fn-type $ Fn Syntax Syntax $ -> Syntax
              quasiquote $ &merge ~acc ~item
          :examples $ []
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns cumulo-reel.style
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
