test_that("projected bounds are sent as latitude and longitude", {
  skip_if_not_installed("sf")
  places <- sf::st_as_sf(
    data.frame(lon = c(-79.55, -79.18), lat = c(43.58, 43.86)),
    coords = c("lon", "lat"), crs = 4326
  )
  projected <- sf::st_transform(places, 3857)
  expected <- c(43.58, -79.55, 43.86, -79.18)

  expect_equal(inat_bbox(projected), expected)
  expect_equal(inat_bbox(as(projected, "Spatial")), expected)
  expect_equal(inat_bbox(places), expected)
  expect_equal(inat_bbox(sf::st_set_crs(places, NA)), expected)
})

test_that("numeric bounds keep their order", {
  bounds <- c(-20, 145, 10, 160)
  expect_identical(inat_bbox(bounds), bounds)
  expect_error(inat_bbox(bounds[1:3]), "4 coordinates")
})
