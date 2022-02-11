#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Thu Feb 10 17:52:50 2022

@author: ssanchezalonso
"""


import pandas as pd

df = pd.read_csv("data.csv")
df[(df['id'] == 48)].to_csv("out.csv", index=False)