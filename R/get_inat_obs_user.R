#' Download observations for a user
#' 
#' @description Get observations from a specific iNaturalist user.
#' @details The user endpoint excludes observations with obscured or private
#' locations, including those hidden for the taxon's protection. A user's
#' profile can therefore show a higher count.
#' @param username username of the iNaturalist user to fetch records
#' @param maxresults the maximum number of results to return
#' @return A data frame of up to \code{maxresults} observations.
#' @examples \dontrun{
#'   m_obs <- get_inat_obs(query="Monarch Butterfly")
#'   get_inat_obs_user(as.character(m_obs$user_login[1]))
#' }
#' @import httr jsonlite
#' @importFrom utils read.csv
#' @importFrom curl has_internet
#' @export


get_inat_obs_user <- function(username, maxresults = 100){
  
  # check Internet connection
  if (!has_internet()) {
    message("No Internet connection.")
    return(invisible(NULL))
  }
  
  base_url <- "https://www.inaturalist.org/"
  # check that iNat can be reached
  if (http_error(base_url)) { # TRUE: 400 or above
    message("iNaturalist API is unavailable.")
    return(invisible(NULL))
  }
  
  q_path <- paste0(username, ".csv")
  ping_path <- paste0(username, ".json")
  
  ping_query <- "&per_page=1&page=1"
  ### Make the first ping to the server to get the number of results
  ### easier to pull down if you make the query in json, but easier to arrange results
  ### that come down in CSV format
  ping <-  GET(base_url, path = paste0("observations/", ping_path), query = ping_query)
  total_res <- as.numeric(ping$headers$`x-total-entries`)
  
  if (identical(ping$status_code, 404L) || identical(total_res, 0)) {
    stop("Your search returned zero results. Perhaps your user does not exist.")
  }
  if (length(total_res) != 1L || is.na(total_res)) {
    stop("iNaturalist did not return an observation count.")
  }
  maxresults <- min(maxresults, total_res)
  page_query <- "&per_page=200&page=1"
  dat <-  GET(base_url, path = paste0("observations/", q_path), query = page_query)
  data_out <- read.csv(text = content(dat, as = "text"))
  if(maxresults > 200){
    for (i in 2:ceiling(maxresults / 200)) {
      page_query <- paste0("&per_page=200&page=", i)
      dat <-  GET(base_url, path = paste0("observations/", q_path), query = page_query)
      data_out <- rbind(data_out, read.csv(text = content(dat, as = "text")))
    }
    
  }
  
  if(maxresults < dim(data_out)[1]){
    data_out <- data_out[seq_len(maxresults), , drop = FALSE]
  }
  
  return(data_out)
}