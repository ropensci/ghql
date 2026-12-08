#' @title Fragment
#' @description ghql fragment class
#' @export
#' @return a `Fragment` class (R6 class)
#' @examples
#' # make a fragment class
#' frag <- Fragment$new()
#'
#' # define a fragment
#' frag$fragment('Watchers', '
#'   fragment on Repository {
#'     watchers(first: 3) {
#'       edges {
#'         node {
#'           name
#'        }
#'     }
#'   }
#' }')
#'
#' # define another fragment
#' frag$fragment('Stargazers', '
#'   fragment on Repository {
#'     stargazers(first: 3) {
#'       edges {
#'         node {
#'           name
#'        }
#'     }
#'   }
#' }')
#' frag
#' frag$fragments
#' frag$fragments$Watchers
#' frag$fragments$Stargazers
Fragment <- R6::R6Class(
  "Fragment",
  portable = TRUE,
  cloneable = FALSE,
  public = list(
    #' @field fragments (list) list of fragments
    fragments = list(),

    #' @description print method for the `Fragment` class
    #' @param x self
    #' @param ... ignored
    print = function(x, ...) {
      cat('<ghql: fragment>', sep = "\n")
      cat('  fragments:\n')
      for (i in seq_along(self$fragments)) {
        cat("   ", names(self$fragments)[i], "\n")
      }
    },

    #' @description create a fragment by name. The fragment is checked
    #' with the 'libgraphqlparser' parser, as queries are in
    #' `Query$query()`, and an invalid fragment stops with an error.
    #' @param name (character) fragment name
    #' @param x (character) the fragment
    #' @return nothing returned; sets fragments internally
    fragment = function(name, x) {
      private$check_fragment(name, x)
      self$fragments <-
        c(
          self$fragments,
          stats::setNames(list(structure(x, class = "fragment", name = name)),
            name)
        )
    }
  ),

  private = list(
    # @description parse the fragment as it will be sent by
    # `GraphqlClient$exec()`, with its name filled in, and stop if it
    # does not parse
    # @param name (character) fragment name
    # @param x (character) the fragment
    check_fragment = function(name, x) {
      force(name)
      force(x)
      named <- sub("fragment on", sprintf("fragment %s on", name), x)
      z <- tryCatch(graphql::graphql2json(named), error = function(e) e)
      if (inherits(z, "error"))
        stop(sprintf("fragment '%s' does not parse: %s", name, z$message),
          call. = FALSE)
    }
  )
)

#' @export
print.fragment <- function(x, ...) cat(gsub("^\n\\s+", "", x), "\n")
