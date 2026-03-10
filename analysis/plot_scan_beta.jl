#!/usr/bin/env julia

using CSV
using DataFrames
using Plots

# scan_beta.csv を読み込んで <m>(β), <E>(β) をプロットするスクリプト

cd(@__DIR__)

df = CSV.read("scan_beta.csv", DataFrame)

# <m> vs β
plt_m = plot(df.beta, df.m,
             xlabel = "β",
             ylabel = "<m>",
             title  = "<m> vs β",
             marker = :o,
             legend = false)

savefig(plt_m, "m_vs_beta.png")
println("m_vs_beta.png を保存しました。")

# <E> vs β
plt_E = plot(df.beta, df.E,
             xlabel = "β",
             ylabel = "<E>",
             title  = "<E> vs β",
             marker = :o,
             legend = false)

savefig(plt_E, "E_vs_beta.png")
println("E_vs_beta.png を保存しました。")
