#!/usr/bin/env julia

using CSV
using DataFrames
using Plots

# trajectory_beta_*.csv から M(t), E(t) をプロットするスクリプト

cd(@__DIR__)

print("読み込むファイル名を入力してください（例: trajectory_beta_0.5.csv）: ")
filename = strip(readline())

df = CSV.read(filename, DataFrame)

# β をファイル名から推定（"trajectory_beta_" の後ろを取り出す簡易実装）
βstr = replace(filename, "trajectory_beta_" => "")
βstr = replace(βstr, ".csv" => "")

# M(t) のプロット
plt_M = plot(df.step, df.M,
             xlabel = "step",
             ylabel = "M",
             title  = "M(t) at β = $βstr",
             legend = false)

out_M = "M_vs_t_beta_$(βstr).png"
savefig(plt_M, out_M)
println(out_M, " を保存しました。")

# E(t) のプロット
plt_E = plot(df.step, df.E,
             xlabel = "step",
             ylabel = "E",
             title  = "E(t) at β = $βstr",
             legend = false)

out_E = "E_vs_t_beta_$(βstr).png"
savefig(plt_E, out_E)
println(out_E, " を保存しました。")
