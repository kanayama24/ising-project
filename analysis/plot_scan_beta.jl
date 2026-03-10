#!/usr/bin/env julia

using CSV
using DataFrames
using Plots

# scan_beta.csv を読み込んで <m>(beta), <E>(beta), <m^2>(beta) をプロットするスクリプト

cd(@__DIR__)

df = CSV.read("scan_beta.csv", DataFrame)

# <m> vs beta
plt_m = plot(df.beta, df.m,
             xlabel = "beta",
             ylabel = "<m>",
             title  = "<m> vs beta",
             marker = :o,
             legend = false)

savefig(plt_m, "m_vs_beta.png")
println("m_vs_beta.png を保存しました。")

# <E> vs beta
plt_E = plot(df.beta, df.E,
             xlabel = "beta",
             ylabel = "<E>",
             title  = "<E> vs beta",
             marker = :o,
             legend = false)

savefig(plt_E, "E_vs_beta.png")
println("E_vs_beta.png を保存しました。")

# <m^2> vs beta
plt_m2 = plot(df.beta, df.m2,
              xlabel = "beta",
              ylabel = "<m^2>",
              title  = "<m^2> vs beta",
              marker = :o,
              legend = false)

savefig(plt_m2, "m2_vs_beta.png")
println("m2_vs_beta.png を保存しました。")
