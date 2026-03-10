#!/usr/bin/env julia

using CSV
using DataFrames
using Plots

# trajectory_beta_*.csv から m(t)^2, E(t) をプロットするスクリプト

cd(@__DIR__)

print("読み込むファイル名を入力してください（例: trajectory_beta_0.5.csv）: ")
filename = strip(readline())

df = CSV.read(filename, DataFrame)

# beta をファイル名から推定（"trajectory_beta_" の後ろを取り出す簡易実装）
beta_str = replace(filename, "trajectory_beta_" => "")
beta_str = replace(beta_str, ".csv" => "")

# m^2(t) のプロット
plt_m2 = plot(df.step, df.m2,
              xlabel = "step",
              ylabel = "m^2",
              title  = "m^2(t) at beta = $beta_str",
              legend = false)

out_m2 = "m2_vs_t_beta_$(beta_str).png"
savefig(plt_m2, out_m2)
println(out_m2, " を保存しました。")

# E(t) のプロット
plt_E = plot(df.step, df.E,
             xlabel = "step",
             ylabel = "E",
             title  = "E(t) at beta = $beta_str",
             legend = false)

out_E = "E_vs_t_beta_$(beta_str).png"
savefig(plt_E, out_E)
println(out_E, " を保存しました。")
