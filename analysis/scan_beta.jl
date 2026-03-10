#!/usr/bin/env julia

# β を変えて <m>, <E> を計算し，CSV に保存するサンプルスクリプト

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

print("β の最小値, 最大値, 刻みをスペース区切りで入力してください（例: 0.1 1.0 0.1）: ")
β_min, β_max, β_step = parse.(Float64, split(readline()))
betas = β_min:β_step:β_max

print("平衡化ステップ数 n_therm を入力してください（例: 5000）: ")
n_therm = parse(Int, readline())

print("測定ステップ数 n_meas を入力してください（例: 1000）: ")
n_meas = parse(Int, readline())

println("scan_beta.jl: L = $L, J = $J で β をスキャンします。")

rows = DataFrame(beta=Float64[], m=Float64[], E=Float64[])

for β in betas
    println("β = $β で計算中...")
    sys = init_ising_system(L; β=β, J=J)

    # 平衡化
    for _ in 1:n_therm
        metropolis_step!(sys)
    end

    # 測定ループ
    m_sum = 0.0
    E_sum = 0.0
    for _ in 1:n_meas
        metropolis_step!(sys)
        m_sum += mean_magnetization(sys)
        E_sum += energy(sys)
    end

    m_avg = m_sum / n_meas
    E_avg = E_sum / n_meas

    push!(rows, (β, m_avg, E_avg))
end

outpath = joinpath(@__DIR__, "scan_beta.csv")
println("結果を ", outpath, " に書き出します。")
CSV.write(outpath, rows)
