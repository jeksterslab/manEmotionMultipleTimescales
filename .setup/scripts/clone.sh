#!/bin/bash

git clone git@github.com:jeksterslab/manEmotionMultipleTimescales.git
rm -rf "$PWD.git"
mv manEmotionMultipleTimescales/.git "$PWD"
rm -rf manEmotionMultipleTimescales
