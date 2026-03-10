#!/usr/bin/env julia

# beta を変えて <m>, <E>, <m^2> を計算し，CSV に保存するサンプルスクリプト
# 有限サイズ L と有限ステップ数 (n_therm, n_meas) での近似であり，
# 転移温度 Tc を「厳密に測定」するよりも，
# 「厳密解の Tc と矛盾しない範囲に転移の兆候がある」ことを確認する目的で使う。
# n_therm は平衡化（ウォームアップ），n_meas は測定に使うステップ数を表す。

using CSV
using DataFrames

# プロジェクト直下のパッケージ本体を読み込み
include("../src/MCIsing2D.jl")
using .MCIsing2D

# パラメータを対話的に入力する（括弧内はデフォルト値の目安）
print("格子サイズ L を入力してください（例: 32）: ")
L = parse(Int, readline())

print("結合定数 J を入力してください（例: 1.0）: ")
J = parse(Float64, readline())

print("beta の最小値, 最大値, 刻みをスペース区切りで入力してください（例: 0.1 1.0 0.1）: ")
beta_min, beta_max, beta_step = parse.(Float64, split(readline()))
betas = beta_min:beta_step:beta_max

print("平衡化ステップ数 n_therm を入力してください（例: 5000）: ")
n_therm = parse(Int, readline())

print("測定ステップ数 n_meas を入力してください（例: 1000）: ")
n_meas = parse(Int, readline())

println("scan_beta.jl: L = $L, J = $J で beta をスキャンします。")

rows = DataFrame(beta=Float64[], m=Float64[], E=Float64[], m2=Float64[])

for beta in betas
    println("beta = $beta で計算中...")
    sys = init_ising_system(L; beta=beta, J=J)

    # 平衡化
    for _ in 1:n_therm
        metropolis_step!(sys)
    end

    # 測定ループ
    m_sum = 0.0
    E_sum = 0.0
    m2_sum = 0.0
    N = L * L
    for _ in 1:n_meas
        metropolis_step!(sys)
        M = total_magnetization(sys)
        m = M / N
        m_sum  += m
        m2_sum += m^2
        E_sum  += energy(sys)
    end

    m_avg  = m_sum / n_meas
    E_avg  = E_sum / n_meas
    m2_avg = m2_sum / n_meas

    push!(rows, (beta, m_avg, E_avg, m2_avg))
end

outpath = joinpath(@__DIR__, "scan_beta.csv")
println("結果を ", outpath, " に書き出します。")
CSV.write(outpath, rows)
