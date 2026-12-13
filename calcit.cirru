
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |phlox/
      :type-slots $ {}
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'calc-wave-height $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn calc-wave-height (x amplitude duration phase)
            * amplitude $ sin $ + phase
              / (* 0.1 x) duration
          :examples $ []
          :schema $ quote $ Fn Number Number Number Number (-> Number)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-quarter-cycle-amplitude)
            :code $ quote $ assert= 10
              calc-wave-height 0 10 2 $ * 0.5 &PI
        'child-state-at-index $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn child-state-at-index (states idx) (>> states idx)
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) Number
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
          :tests $ [] $ %{} 'TestEntry (:name |preserves-numeric-cursor)
            :code $ quote $ assert= ([] 2)
              .unwrap $ get
                child-state-at-index
                  {} $ :cursor $ []
                  , 2
                , :cursor
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :states store
                cursor $ phlox.util/prop-cursor states
                state $ phlox.util/prop-map-or states :data $ {}
                waves $ match (phlox.util/prop-list state :waves)
                  (:some items) (map items prop->wave)
                  (:none)
                    [] (app.schema/Wave :duration 2 :amplitude 10 :phase 1) (app.schema/Wave :duration 2 :amplitude 10 :phase 1) (app.schema/Wave :duration 2 :amplitude 10 :phase 1)
              container ({})
                container
                  {} $ :position $ [] 80 120
                  , & $ -> waves $ map-indexed
                    fn (idx wave)
                      comp-control-wave (child-state-at-index states idx)
                        [] 0 $ * idx 200
                        , wave $ fn (new-wave d!)
                          hint-fn $ Fn app.schema/Wave phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                          d! cursor $ assoc state :waves $ map (&list:assoc waves idx new-wave) wave->prop
                          , &unit
                comp-wave-combined ([] 740 140) waves
                comp-wave-circled (>> states :circled) ([] 1000 480) waves
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-control-wave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-control-wave (states position wave on-change)
            container
              {} $ :position position
              comp-slider (>> states :amplitude)
                {}
                  :position $ [] 0 40
                  :title |Amplitude
                  :value $ :amplitude wave
                  :unit 0.1
                  :min 0
                  :on-change $ phlox.core/on-fn $ fn (v d!)
                    match (phlox.util/val->number v)
                      (:some n)
                        on-change (assoc wave :amplitude n) d!
                      (:none) &unit
              comp-slider (>> states :duration)
                {}
                  :position $ [] 160 40
                  :title |Duration
                  :value $ :duration wave
                  :unit 0.01
                  :min 0.01
                  :on-change $ phlox.core/on-fn $ fn (v d!)
                    match (phlox.util/val->number v)
                      (:some n)
                        on-change (assoc wave :duration n) d!
                      (:none) &unit
              comp-slider (>> states :phase)
                {}
                  :position $ [] 320 40
                  :title |Phase
                  :value $ :phase wave
                  :unit 0.01
                  :min 0
                  :on-change $ phlox.core/on-fn $ fn (v d!)
                    match (phlox.util/val->number v)
                      (:some n)
                        on-change (assoc wave :phase n) d!
                      (:none) &unit
              comp-wave ([]) (:amplitude wave) (:duration wave) (:phase wave)
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (List Number) app.schema/Wave
            Fn app.schema/Wave phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
            -> phlox.schema/PhloxElement
            :features :io :js-ffi :state
        'comp-wave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-wave (position amplitude duration phase)
            let
                points $ -> (range 200)
                  map $ fn (x)
                    [] (* 3 x) (calc-wave-height x amplitude duration phase)
              container
                {} $ :position position
                path-graphics ([] 0 0)
                  concat
                    []
                      PathOp :line-style (hslx 0 0 100) 1 0.3
                      PathOp :move-to $ [] 0 0
                      PathOp :line-to $ [] 200 0
                      PathOp :move-to $ [] 0 -20
                      PathOp :line-to $ [] 0 20
                      PathOp :line-style (hslx 0 0 100) 1 1
                      PathOp :move-to $ .unwrap $ first points
                    -> points $ map $ fn (p) (PathOp :line-to p)
          :examples $ []
          :schema $ quote $ Fn (List Number) Number Number Number (-> phlox.schema/PhloxElement)
        'comp-wave-circled $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-wave-circled (states position waves)
            let
                cursor $ phlox.util/prop-cursor states
                state $ phlox.util/prop-map-or states :data $ {} (:factor 1)
                factor $ phlox.util/prop-number-or state :factor 1
                points $ -> (range 200)
                  map $ fn (x)
                    let
                        h $ -> waves
                          map $ fn (wave)
                            calc-wave-height x (:amplitude wave) (:duration wave) (:phase wave)
                          .foldl 0 &+
                        angle $ * x 0.1 factor
                      []
                        * h $ cos angle
                        * h $ sin angle
              container
                {} $ :position position
                comp-slider (>> states :duration)
                  {}
                    :position $ [] 160 40
                    :title |Factor
                    :value factor
                    :unit 0.01
                    :min 0.01
                    :on-change $ phlox.core/on-fn $ fn (v d!)
                      match (phlox.util/val->number v)
                        (:some n)
                          d! cursor $ assoc state :factor n
                        (:none) &unit
                path-graphics ([] 0 0)
                  concat
                    []
                      PathOp :line-style (hslx 0 0 100) 1 1
                      PathOp :move-to $ .unwrap $ first points
                    -> points $ map $ fn (p) (PathOp :line-to p)
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (List Number) (List app.schema/Wave) (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-wave-combined $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-wave-combined (position waves)
            let
                points $ -> (range 200)
                  map $ fn (x)
                    [] (* x 3)
                      -> waves
                        map $ fn (wave)
                          calc-wave-height x (:amplitude wave) (:duration wave) (:phase wave)
                        .foldl 0 &+
              container
                {} $ :position position
                path-graphics ([] 0 0)
                  concat
                    []
                      PathOp :line-style (hslx 0 0 100) 1 0.3
                      PathOp :move-to $ [] 0 0
                      PathOp :line-to $ [] 200 0
                      PathOp :move-to $ [] 0 -20
                      PathOp :line-to $ [] 0 20
                      PathOp :line-style (hslx 0 0 100) 1 1
                      PathOp :move-to $ .unwrap $ first points
                    -> points $ map $ fn (p) (PathOp :line-to p)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List app.schema/Wave) (-> phlox.schema/PhloxElement)
        'prop->wave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn prop->wave (item)
            let
                m $ .unwrap-or (phlox.util/val->map item) ({})
              app.schema/Wave :amplitude (phlox.util/prop-number-or m :amplitude 10) :duration (phlox.util/prop-number-or m :duration 2) :phase $ phlox.util/prop-number-or m :phase 1
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxPropValue (-> app.schema/Wave)
          :tests $ [] $ %{} 'TestEntry (:name |roundtrip-wave-prop)
            :code $ quote $ assert= (app.schema/Wave :amplitude 12 :duration 3 :phase 0.5)
              prop->wave $ wave->prop $ app.schema/Wave :amplitude 12 :duration 3 :phase 0.5
        'wave->prop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn wave->prop (wave)
            {}
              :amplitude $ :amplitude wave
              :duration $ :duration wave
              :phase $ :phase wave
          :examples $ []
          :schema $ quote $ Fn app.schema/Wave (-> phlox.schema/PhloxPropValue)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            phlox.core :refer $ defcomp hslx rect circle text container path-graphics create-list >>
            phlox.schema :refer $ PathOp
            phlox.comp.slider :refer $ comp-slider
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'cdn? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def cdn? (detect-cdn?)
          :examples $ []
          :schema $ quote Bool
        'detect-cdn? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn detect-cdn? ()
            cond
                calcit.js/exists? js/window
                , false
              (calcit.js/exists? js/process)
                let
                    raw js/process.env.cdn
                  if (js-present? raw)
                    = |true $ expect-string |process.env.cdn raw
                    , false
              true false
          :examples $ []
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev? true
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |http://cdn.tiye.me/phlox/) (:title |Phlox) (:icon |http://cdn.tiye.me/logo/quamolit.png) (:storage-key |phlox)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ js-ffi.contract :refer $ expect-string
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store schema/store
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            reset! *store $ updater @*store op
              decode-map-as (shortid/generate) String
              decode-map-as (js/Date.now) Number
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :js-ffi :state)
        'dispatch-phlox! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-phlox! (event)
            when dev? $ println |dispatch! event
            match event
              (:states cursor data-opt)
                match data-opt
                  (:some data)
                    dispatch! $ schema/Op :states cursor data
                  (:none) &unit
              (:op op-tag data-opt)
                match op-tag
                  :hydrate-storage $ match data-opt
                    (:some data)
                      dispatch! $ schema/Op :hydrate-storage $ schema/read-store data
                    (:none) &unit
                  _ $ println "|unknown op" op-tag data-opt
            , &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (; js/console.log PIXI)
            -> (calcit.js/new FontFaceObserver "|Josefin Sans") (phlox.core/ffi-load-font)
              phlox.core/ffi-then $ fn (event) (render-app!)
            add-watch! *store :change $ fn (store prev) (render-app!)
            println "|App Started"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated.") (clear-phlox-caches!) (remove-watch! *store :change)
            add-watch! *store :change $ fn (store prev) (render-app!)
            render-app-with-options! $ {} $ :swap? true
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-app-with-options! $ {}
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app-with-options! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app-with-options! (options)
            render! (comp-container @*store) dispatch-phlox! options
          :examples $ []
          :schema $ quote $ Fn (Map Tag Bool) (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (|pixi.js :as PIXI)
            phlox.core :refer $ render! clear-phlox-caches!
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :refer $ dev?
            |shortid :as shortid
            app.updater :refer $ updater
            |fontfaceobserver-es :default FontFaceObserver
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:tab Tag) (:x Number) (:keyboard-on? Bool) (:counted Number)
            :states $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
            :cursor $ List phlox.schema/PhloxChildKey
          :examples $ []
          :schema $ quote StructDef
        'Wave $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Wave (:amplitude Number) (:duration Number) (:phase Number)
          :examples $ []
          :schema $ quote StructDef
        'decode-prop-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-prop-map (m)
            foldl (&map:to-list m)
              assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
              fn (acc pair)
                hint-fn $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (Tuple phlox.schema/PhloxChildKey Dynamic)
                  -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
                let[] (k v) pair $ match (decode-prop-value v)
                  (:some val) (assoc acc k val)
                  (:none) acc
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey Dynamic)
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
            :open :decode
        'decode-prop-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-prop-value (v)
            cond
                bool? v
                assert-type
                  Some $ decode-map-as v Bool
                  Option phlox.schema/PhloxPropValue
              (number? v)
                assert-type
                  Some $ decode-map-as v Number
                  Option phlox.schema/PhloxPropValue
              (string? v)
                assert-type
                  Some $ decode-map-as v String
                  Option phlox.schema/PhloxPropValue
              (tag? v)
                assert-type
                  Some $ decode-map-as v Tag
                  Option phlox.schema/PhloxPropValue
              (list? v)
                assert-type
                  Some $ foldl
                    decode-map-as v $ List Dynamic
                    assert-type ([]) (List phlox.schema/PhloxPropValue)
                    fn (acc item)
                      hint-fn $ Fn (List phlox.schema/PhloxPropValue) Dynamic $ -> (List phlox.schema/PhloxPropValue)
                      match (decode-prop-value item)
                        (:some val) (append acc val)
                        (:none) acc
                  Option phlox.schema/PhloxPropValue
              (map? v)
                assert-type
                  Some $ decode-prop-map $ decode-map-as v (Map phlox.schema/PhloxChildKey Dynamic)
                  Option phlox.schema/PhloxPropValue
              true $ assert-type None $ Option phlox.schema/PhloxPropValue
          :examples $ []
          :schema $ quote $ Fn Dynamic
            -> $ Option phlox.schema/PhloxPropValue
            :open :decode
        'read-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-store (raw)
            let
                fields $ decode-map-as
                  if (struct? raw) (&struct:to-map raw) raw
                  Map Tag Dynamic
                states-raw $ match (get fields :states)
                  (:some raw-states)
                    decode-map-as raw-states $ Map phlox.schema/PhloxChildKey Dynamic
                  (:none)
                    assert-type ({}) (Map phlox.schema/PhloxChildKey Dynamic)
                states $ decode-prop-map states-raw
                tab $ match (get fields :tab)
                  (:some v) (decode-map-as v Tag)
                  (:none) :drafts
                x $ match (get fields :x)
                  (:some v) (decode-map-as v Number)
                  (:none) 0
                keyboard-on? $ match (get fields :keyboard-on?)
                  (:some v) (decode-map-as v Bool)
                  (:none) false
                counted $ match (get fields :counted)
                  (:some v) (decode-map-as v Number)
                  (:none) 0
                cursor $ match (get fields :cursor)
                  (:some v)
                    decode-map-as v $ List phlox.schema/PhloxChildKey
                  (:none)
                    assert-type ([]) (List phlox.schema/PhloxChildKey)
              Store :tab tab :x x :keyboard-on? keyboard-on? :counted counted :states states :cursor cursor
          :examples $ []
          :schema $ quote $ Fn Raw (-> Store) (:generics Raw) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-defaults-from-explicit-nil)
            :code $ quote $ let
                fields $ &struct:to-map store
                slider $ {} (:dragging? true) (:x0 20)
                legacy $ {} (:data nil)
                  :circled $ {} $ :data nil
                  2 $ {} $ :amplitude
                    {} $ :data slider
                restored $ read-store $ assoc fields :states legacy
              assert=
                {}
                  :circled $ {}
                  2 $ {} $ :amplitude
                    {} $ :data slider
                :states restored
              assert= store $ read-store store
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :tab :drafts :x 0 :keyboard-on? false :counted 0 :states ({}) :cursor $ []
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op _op-id _op-time)
            match op
              (:states cursor data) (write-state store cursor data)
              (:hydrate-storage stored) stored
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-mixed-state-tree)
            :code $ quote $ let
                panel $ {} $ :waves ([])
                factor $ {} $ :factor 2
                slider $ {} (:dragging? true) (:x0 20) (:v0 2)
                next $ -> app.schema/store
                  updater
                    app.schema/Op :states ([]) panel
                    , |panel 0
                  updater
                    app.schema/Op :states ([] :circled) factor
                    , |factor 0
                  updater
                    app.schema/Op :states ([] 2 :amplitude) slider
                    , |slider 0
              assert=
                {} (:data panel)
                  :circled $ {} $ :data factor
                  2 $ {} $ :amplitude
                    {} $ :data slider
                :states next
        'write-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-state (store cursor data)
            assoc store :states $ phlox.cursor/assoc-state-path (:states store) (conj cursor :data) data
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
