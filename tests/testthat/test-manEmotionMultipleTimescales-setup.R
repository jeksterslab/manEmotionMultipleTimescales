## ---- test-manEmotionMultipleTimescales-setup
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = text,
      code = {
        testthat::expect_true(
          object = TRUE
        )
      }
    )
  },
  text = "test-manEmotionMultipleTimescales-setup"
)
