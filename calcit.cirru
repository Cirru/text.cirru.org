
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {} $ :js-ffi :error
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |respo-markdown.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :downloader $ {} (:description "|Generate project download metadata") (:init-fn 'app.dl/main!) (:mode :js) (:reload-fn 'app.dl/main!) (:target :node)
      :feature-policy $ {} $ :js-ffi :error
      :modules $ [] |js-ffi/
      :type-slots $ {}
  :files $ {}
    'app.catalog $ %{} 'FileEntry
      :defs $ {}
        'ProjectEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ProjectEntry
            :name $ Option String
            :title String
            :repo String
            :readme $ Option String
            :type $ Option String
          :examples $ []
          :schema $ quote StructDef
        'ProjectSection $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ProjectSection (:title String)
            :projects $ List app.catalog/ProjectEntry
          :examples $ []
          :schema $ quote StructDef
        'decode-edn-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-edn-str (m k)
            match
              get m $ EdnValue :tag k
              (:some v)
                match v
                  (:string s) (Some s)
                  _ None
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option String
        'decode-project-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-project-entry (item)
            match item
              (:map m)
                let
                    title $ match (decode-edn-str m |title)
                      (:some s) s
                      (:none) (raise "|Missing project :title")
                    repo $ match (decode-edn-str m |repo)
                      (:some s) s
                      (:none) (raise "|Missing project :repo")
                  app.catalog/ProjectEntry :name (decode-edn-str m |name) :title title :repo repo :readme (decode-edn-str m |readme) :type $ decode-edn-str m |type
              _ $ raise "|Expected map for ProjectEntry"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> ProjectEntry)
        'decode-project-section $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-project-section (item)
            match item
              (:map m)
                let
                    title $ match (decode-edn-str m |title)
                      (:some s) s
                      (:none) (raise "|Missing section :title")
                    projects $ match
                      get m $ EdnValue :tag |projects
                      (:some v)
                        match v
                          (:list xs) (map xs decode-project-entry)
                          _ $ raise "|Expected list for :projects"
                      (:none) (raise "|Missing section :projects")
                  app.catalog/ProjectSection :title title :projects projects
              _ $ raise "|Expected map for ProjectSection"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> ProjectSection)
        'inline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline (path)
            read-file $ str |data/ path
          :examples $ []
          :schema $ quote $ Macro (Expr String)
            -> $ Expr String
            :capabilities :fs-read
        'projects-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def projects-list
            match
              edn:parse $ inline |projects.cirru
              (:ok v)
                match v
                  (:list xs) (map xs decode-project-section)
                  _ $ raise "|Expected list for projects.cirru"
              (:err msg)
                raise $ str "|Failed to parse projects.cirru: " msg
          :examples $ []
          :schema $ quote $ List ProjectSection
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.catalog
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'ElementTagHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ElementTagHost (:tag-name 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :tag-name |tagName
          :schema $ quote Trait
        'HighlightJsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightJsHost
            .highlight-auto $ Fn app.comp.container/HighlightJsHost String $ -> app.comp.container/HighlightResultHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :highlight-auto |highlightAuto
          :schema $ quote Trait
        'HighlightResultHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightResultHost (:value 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'LinkTargetHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait LinkTargetHost (:tag-name 'String) (:href 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :tag-name |tagName
          :schema $ quote Trait
        'MarkdownHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait MarkdownHost
            .render $ Fn app.comp.container/MarkdownHost String $ -> String
            .use! $ Fn app.comp.container/MarkdownHost
              Fn app.comp.container/MarkdownHost JsObject $ -> Unit
              , JsObject $ -> app.comp.container/MarkdownHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :use! |use
          :schema $ quote Trait
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ :states store
                cursor $ decode-map-as
                    get states :cursor
                    , .unwrap-or $ []
                  List respo.schema/CoordKey
                state $
                  get states :data
                  , .unwrap-or $ {} (:page |Cirru/text.cirru.org)
                page $ match
                  try-decode-map-as state $ Map respo.schema/CoordKey app.schema/StateValue
                  (:ok state-map)
                    match (get state-map :page)
                      (:some raw)
                        match raw
                          (String p) p
                          _ |Cirru/text.cirru.org
                      (:none) |Cirru/text.cirru.org
                  (:err _) |Cirru/text.cirru.org
              div
                {} $ :style $ .merge ui/global ui/fullscreen ui/row
                list->
                  {} $ :style $ {} (:overflow :auto) (:padding-bottom 200)
                  -> app.catalog/projects-list $ map-indexed $ fn (idx section)
                    let
                        section-title $ :title section
                        projects $ :projects section
                      [] idx $ div
                        {} $ :style $ {} (:padding 16)
                        <> section-title $ {}
                          :color $ hsl 0 0 70
                          :font-size 20
                          :font-family ui/font-fancy
                        list->
                          {} $ :style $ {} (:padding-left 16)
                          map projects $ fn (project)
                            let
                                project-name $ .unwrap-or (:name project) |forked-repo
                                project-title $ :title project
                              []
                                .unwrap-or (:name project) (:repo project)
                                div
                                  {}
                                    :on-click $ fn (e d!)
                                      hint-fn $ Fn respo.schema/RespoEvent
                                        Fn app.schema/Op $ -> Unit
                                        -> Unit
                                      d! $ app.schema/Op :states cursor $ {} (:page project-name)
                                    :style $ {} $ :cursor :pointer
                                    :class-name $ str |entry-link $ if (= project-name page) "| is-selected" |
                                  <> project-title
                div
                  {} $ :style $ .merge ui/expand
                    {} (:padding "|16px 48px") (:overflow |auto) (:padding-bottom |200px)
                  div
                    {} $ :style ui/row-parted
                    span $ {}
                    span ({}) (<> "|Rendered with: ")
                      a $ {} (:inner-text page) (:target |_blank)
                        :href $ str |https://github.com/ page
                  div $ {}
                    :style $ {} $ :max-width 800
                    :class-name |about
                    :innerHTML $ render-markdown $ .unwrap-or (get projects-dict page) "|No README. Probably a forked project."
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      open-link-from-event! e
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :state
        'inline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline (path)
            read-file $ str |data/ path
          :examples $ []
          :schema $ quote $ Macro (Expr String)
            -> $ Expr String
            :capabilities :fs-read
        'open-link-from-event! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn open-link-from-event! (data)
            let
                event $ js-ffi.browser/event-host $ :event data
              match (js-ffi.browser/event-target-element event)
                (:some element)
                  let
                      target $ js-cast element 'app.comp.container/ElementTagHost
                    when
                      = |A $ .-tag-name target
                      .prevent-default! event
                      js-ffi.browser/window-open $ .-href $ js-cast target 'app.comp.container/LinkTargetHost
                    , &unit
                (:none) &unit
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn respo.schema/RespoEvent (-> Unit) (:features :js-ffi)
        'projects-dict $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def projects-dict
            {}
              |Cirru/parser.ex $ inline |files/Cirru/parser.ex.md
              |Cirru/gulp-cirru-script $ inline |files/Cirru/gulp-cirru-script.md
              |Cirru/parser.clj $ inline |files/Cirru/parser.clj.md
              |Cirru/parser.ts $ inline |files/Cirru/parser.ts.md
              |Cirru/parser.rs $ inline |files/Cirru/parser.rs.md
              |Cirru/writer $ inline |files/Cirru/writer.md
              |Cirru/writer.clj $ inline |files/Cirru/writer.clj.md
              |Cirru/writer.ts $ inline |files/Cirru/writer.ts.md
              |Cirru/writer.nim $ inline |files/Cirru/writer.nim.md
              |Cirru/cirru-light-editor $ inline |files/Cirru/cirru-light-editor.md
              |Cirru/vim-cirru $ inline |files/Cirru/vim-cirru.md
              |Cirru/zed-cirru $ inline |files/Cirru/zed-cirru.md
              |Cirru/diff-patch $ inline |files/Cirru/diff-patch.md
              |Cirru/cirru-fractal-editor $ inline |files/Cirru/cirru-fractal-editor.md
              |Cirru/parser.go $ inline |files/Cirru/parser.go.md
              |Cirru/parser.nim $ inline |files/Cirru/parser.nim.md
              |Cirru/cirru-folding-code $ inline |files/Cirru/cirru-folding-code.md
              |Cirru/parser.py $ inline |files/Cirru/parser.py.md
              |Cirru/vertical-coding $ inline |files/Cirru/vertical-coding.md
              |Cirru/gulp-cirru-html $ inline |files/Cirru/gulp-cirru-html.md
              |Cirru/interpreter.go $ inline |files/Cirru/interpreter.go.md
              |calcit-lang/calcit-runner.nim $ inline |files/calcit-lang/calcit-runner.nim.md
              |Cirru/CirruParser.jl $ inline |files/Cirru/CirruParser.jl.md
              |Cirru/parser.moon $ inline |files/Cirru/parser.moon.md
              |Cirru/cirru-rainbow $ inline |files/Cirru/cirru-rainbow.md
              |Cirru/sepal.rb $ inline |files/Cirru/sepal.rb.md
              |Cirru/script-console $ inline |files/Cirru/script-console.md
              |Cirru/json-loader $ inline |files/Cirru/json-loader.md
              |Cirru/sepal.moon $ inline |files/Cirru/sepal.moon.md
              |Cirru/logo.cirru.org $ inline |files/Cirru/logo.cirru.org.md
              |Cirru/cirru-table $ inline |files/Cirru/cirru-table.md
              |Cirru/cirru-html $ inline |files/Cirru/cirru-html.md
              |Cirru/highlight.js $ inline |files/Cirru/highlight.js.md
              |Cirru/js-interpret $ inline |files/Cirru/js-interpret.md
              |Cirru/text.cirru.org $ inline |files/Cirru/text.cirru.org.md
              |Cirru/sublime-cirru $ inline |files/Cirru/sublime-cirru.md
              |Cirru/parser.coffee $ inline |files/Cirru/parser.coffee.md
              |Cirru/sexpr-wasm-json $ inline |files/Cirru/sexpr-wasm-json.md
              |Cirru/cirru-color $ inline |files/Cirru/cirru-color.md
              |Cirru/calcit-theme.calcit $ inline |files/Cirru/calcit-theme.calcit.md
              |Cirru/minifier.clj $ inline |files/Cirru/minifier.clj.md
              |Cirru/parser.hs $ inline |files/Cirru/parser.hs.md
              |Cirru/parser.purs $ inline |files/Cirru/parser.purs.md
              |Cirru/sepal.ex $ inline |files/Cirru/sepal.ex.md
              |Cirru/cirru-wasm-ast $ inline |files/Cirru/cirru-wasm-ast.md
              |Cirru/cirru-candy-box $ inline |files/Cirru/cirru-candy-box.md
              |Cirru/cirruparser-rkt $ inline |files/Cirru/cirruparser-rkt.md
              |Cirru/clir $ inline |files/Cirru/clir.md
              |Cirru/sepal.clj $ inline |files/Cirru/sepal.clj.md
              |Cirru/sepal $ inline |files/Cirru/sepal.md
              |Cirru/cirru-script-loader $ inline |files/Cirru/cirru-script-loader.md
              |Cirru/brackets-cirru $ inline |files/Cirru/brackets-cirru.md
              |Cirru/cirru-wasm-cli $ inline |files/Cirru/cirru-wasm-cli.md
              |Cirru/sepal.py $ inline |files/Cirru/sepal.py.md
              |Cirru/cirrusepal-rkt $ inline |files/Cirru/cirrusepal-rkt.md
              |Cirru/cirru-writer $ inline |files/Cirru/cirru-writer.md
              |Cirru/cirru-interpreter $ inline |files/Cirru/cirru-interpreter.md
              |Cirru/parser-combinator.clj $ inline |files/Cirru/parser-combinator.clj.md
              |Cirru/scirpus $ inline |files/Cirru/scirpus.md
              |Cirru/cirru-html-js $ inline |files/Cirru/cirru-html-js.md
              |Cirru/cirru-editor $ inline |files/Cirru/cirru-editor.md
              |Cirru/lein-cirru-sepal $ inline |files/Cirru/lein-cirru-sepal.md
              |Cirru/cirru-json $ inline |files/Cirru/cirru-json.md
              |Cirru/cirru-edn $ inline |files/Cirru/cirru-edn.md
              |Cirru/cirru-edn.purs $ inline |files/Cirru/cirru-edn.purs.md
              |Cirru/cirru-edn.nim $ inline |files/Cirru/cirru-edn.nim.md
              |Cirru/cirru-edn.rs $ inline |files/Cirru/cirru-edn.rs.md
              |Cirru/cirru-script $ inline |files/Cirru/cirru-script.md
              |Cirru/parser.rb $ inline |files/Cirru/parser.rb.md
              |Cirru/cirru-from-html $ inline |files/Cirru/cirru-from-html.md
              |Cirru/language-cirru $ inline |files/Cirru/language-cirru.md
              |Cirru/cirru-mustache $ inline |files/Cirru/cirru-mustache.md
              |Cirru/script.cirru.org $ inline |files/Cirru/script.cirru.org.md
              |Cirru/cirru-table-redo $ inline |files/Cirru/cirru-table-redo.md
              |Cirru/cirru-shell $ inline |files/Cirru/cirru-shell.md
              |Cirru/codemirror-cirru $ inline |files/Cirru/codemirror-cirru.md
              |Cirru/CirruSepal.jl $ inline |files/Cirru/CirruSepal.jl.md
              |Cirru/jiuzhang-lang $ inline |files/Cirru/jiuzhang-lang.md
          :examples $ []
          :schema $ quote $ Map String String
        'render-markdown $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-markdown (text)
            let
                highlight $ js-cast hljs app.comp.container/HighlightJsHost
                renderer $ js-cast
                  calcit.js/new Remarkable $ js-object (:breaks true)
                    :highlight $ fn (code lang)
                      hint-fn $ Fn String String (-> String) (:features :js-ffi)
                      if (= lang |cirru)
                        decode-map-as (cirru-color/generate code) String
                        .-value $ .highlight-auto highlight code
                  , app.comp.container/MarkdownHost
              let
                  plugin linkify
                if
                  = |function $ js/typeof plugin
                  .use! renderer
                    fn (md _options)
                      hint-fn $ Fn MarkdownHost JsObject (-> Unit) (:features :js-ffi)
                      let
                          apply-plugin $ js-cast plugin $ Fn MarkdownHost (-> Unit)
                        apply-plugin md
                      , &unit
                    js-object
                  raise "|Expected Remarkable linkify plugin function"
              .render renderer text
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> list-> <> div button textarea span input a
            respo.comp.space :refer $ =<
            reel.comp.reel :refer $ comp-typed-reel
            respo-md.comp.md :refer $ comp-md
            app.config :refer $ dev?
            |remarkable :refer $ Remarkable
            |remarkable/linkify :refer $ linkify
            |cirru-color :as cirru-color
            |highlight.js :default hljs
            applied-science.js-interop :as j
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'cdn? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn cdn? ()
            = |true $ .unwrap-or (get-env |cdn) |false
          :examples $ []
          :schema $ quote $ Fn (-> Bool) (:features :io)
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/text.cirru.org/)
              :title "|Cirru is a indentation-based grammar for programming"
              :icon |http://cdn.tiye.me/logo/cirru.png
              :storage-key |text.cirru.org
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.dl $ %{} 'FileEntry
      :defs $ {}
        'AxiosDataHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait AxiosDataHost (:content 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'AxiosHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait AxiosHost
            .get $ Fn app.dl/AxiosHost String JsObject $ -> app.dl/NodePromiseHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'AxiosResponseHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait AxiosResponseHost (:data 'app.dl/AxiosDataHost)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'BufferHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait BufferHost
            .to-string $ Fn app.dl/BufferHost String $ -> String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} $ :to-string |toString
          :schema $ quote Trait
        'NodePromiseHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait NodePromiseHost
            .then $ Fn app.dl/NodePromiseHost
              Fn app.dl/AxiosResponseHost $ -> Unit
              -> app.dl/NodePromiseHost
            .catch $ Fn app.dl/NodePromiseHost
              Fn JsObject $ -> Unit
              -> app.dl/NodePromiseHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'download-projects $ %{} 'CodeEntry (:doc |)
          :code $ quote $ fn (xs c)
            hint-fn $ Fn (List String) Number (-> Bool) (:features :js-ffi) (:async)
            let
                project-name $
                  first xs
                  , .unwrap-or |
                link $ str |https://api.github.com/repos/ project-name |/readme
              calcit.js/js-await $ p-download-doc project-name link
              println |Finished c "|projects... More:" $ to-lispy-string $ take xs 3
              if
                empty? $ rest xs
                do (println "|All finished.") true
                recur (rest xs) (inc c)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn (List String) Number (-> Bool) (:features :io :js-ffi)
        'handle-download-response $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-download-response (project-name response)
            let
                content $ .-content $ .-data response
                buffer $ unsafe-coerce (js/Buffer.from content |base64) app.dl/BufferHost
              fs/writeFileSync (str |data/files/ project-name |.md) (.to-string buffer |utf8)
              println |Wrote-to project-name
              , &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String AxiosResponseHost (-> Unit) (:features :io :js-ffi)
        'log-download-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-download-error (link error) (js/console.error "|Failed to download README:" link) &unit
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String JsObject (-> Unit) (:features :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            hint-fn $ Fn (-> Unit) (:features :js-ffi) (:async)
            let
                repos $ mapcat app.catalog/projects-list $ fn (section)
                  map (:projects section)
                    fn (project) (:repo project)
                project-names $ -> repos
                  filter $ fn (link)
                    not $ or (includes? link |/ace) (includes? link |/pygments-main)
                  map $ fn (link) (&str:replace link |https://github.com/ |)
              println "|There are " (.len repos) |projects
              calcit.js/js-await $ download-projects (drop project-names 0) 1
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'p-download-doc $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn p-download-doc (project-name link)
            let
                client $ js-cast axios app.dl/AxiosHost
                token $ .unwrap-or (get-env |GITHUB_TOKEN) |
                request $ .get client link $ js-object
                  :headers $ js-object $ |Authorization (str "|Bearer " token)
                handled $ .then request $ fn (response) (handle-download-response project-name response)
              .catch handled $ fn (error) (log-download-error link error)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :node)
          :schema $ quote $ Fn String String (-> NodePromiseHost) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.dl
          :require (|axios :default axios) (|fs :as fs)
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'HighlightHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightHost
            .register-language! $ Fn app.main/HighlightHost String JsObject $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :register-language! |registerLanguage
          :schema $ quote Trait
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!)
              :timestamp $ js-ffi.shared/date-now-snapshot
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev?
              do (calcit.js/load-console-formatter!) |dev
              , |release
            register-language! |clojure lang-clojure
            register-language! |python lang-python
            register-language! |bash lang-bash
            register-language! |elixir lang-elixir
            register-language! |haskell lang-haskell
            render-app!
            add-watch! *reel :changes $ fn (r p) (render-app!)
            ; js/window.addEventListener |beforeunload persist-storage!
            ; flipped js/setInterval 60 persist-storage!
            ; let
              (raw (js/localStorage.getItem (:storage-key config/site)))
              when (some? raw)
                dispatch! :hydrate-storage $ format-cirru-edn raw
            println "|App started."
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            .unwrap $ query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            , &unit
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            js-ffi.browser/storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'register-language! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn register-language! (name language)
            .register-language! (js-cast hljs 'app.main/HighlightHost) name language
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String JsObject (-> Unit) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (remove-watch! *reel :changes) (clear-cache!)
                add-watch! *reel :changes $ fn (reel prev) (render-app!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                let
                    show-ok! $ js-cast hud! $ Fn String String (-> Unit)
                  show-ok! |ok~ |Ok
              let
                  show-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                show-err! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'snippets $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn snippets ()
            println $ config/cdn?
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            app.config :as config
            |highlight.js :default hljs
            |highlight.js/lib/languages/clojure :default lang-clojure
            |highlight.js/lib/languages/bash :default lang-bash
            |highlight.js/lib/languages/python :default lang-python
            |highlight.js/lib/languages/elixir :default lang-elixir
            |highlight.js/lib/languages/haskell :default lang-haskell
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            reel.typed :as typed
            respo.ffi.browser :refer $ query-selector
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) (Map Tag String)
            :content String
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag (List StateValue) (Map respo.schema/CoordKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :content String
          :examples $ []
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-store (data)
            let
                fields $ match (try-struct->map data)
                  (:some m) m
                  (:none) data
              match (try-decode-map-as fields Store)
                (:ok stored) (Some stored)
                (:err _) None
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option Store
            :generics Input
            :open :decode
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states ({}) :content |
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                assoc store :states $ decode-map-as
                  update-state-tree (:states store) cursor s
                  Map respo.schema/CoordKey app.schema/StateValue
              (:content data) (assoc store :content data)
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn Store Op String Number (-> Store)
          :tests $ [] $ %{} 'TestEntry (:name |nominal-store-operations)
            :code $ quote $ let
                initial $ Store :states ({}) :content |
                content-store $ updater initial (Op :content |hello) |content-op 1
                hydrated $ Store :states ({}) :content |restored
              assert= (assoc initial :content |hello) content-store
              assert= hydrated $ updater content-store (Op :hydrate-storage hydrated) |hydrate-op 2
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require
            respo.cursor :refer $ update-state-tree
            app.schema :refer $ Op Store
