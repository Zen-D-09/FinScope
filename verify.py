import numpy as np, pandas as pd

d = pd.read_csv("panel.csv")
r = d.r.values.reshape(-1, 24)
x = (
    d.groupby("t")[["roe", "debt", "mom", "cash"]].rank().values.reshape(-1, 24, 4)
    - 12.5
) / 11.5
x[:, :, 1] *= -1
risk = (
    (d.debt >= 70).astype(int) + (d.roe < 0).astype(int) + (d.cash < 0).astype(int)
).values.reshape(-1, 24)
out = []
for w, g in [(0, 0), (0, 1), (0.65, 0), (0.65, 1), (0, 2)]:
    nav = [1]
    prev = np.zeros(24)
    for i in range(37, 73):
        X = x[i - 25 : i - 1].reshape(-1, 4)
        y = r[i - 25 : i - 1]
        y = (y - y.mean(axis=1, keepdims=True)).ravel()
        b = np.linalg.solve(X.T @ X + 20 * np.eye(4), X.T @ y)
        scores = x[i] @ (w * b / abs(b).sum() + (1 - w) / 4)
        if g == 1:
            scores[risk[i] >= 2] = -np.inf
        weights = np.zeros(24)
        weights[
            np.lexsort((d.code.values[:24], -np.round(50 + 50 * scores, 9)))[:8]
        ] = (1 / 8)
        if g == 2:
            weights[:] = 1 / 24
        holdings = weights * (1 + r[i])
        nav.append(nav[-1] * (1 - abs(prev - weights).sum() * 0.001) * holdings.sum())
        prev = holdings / holdings.sum()
    out.append([nav[-1] - 1, min(nav / np.maximum.accumulate(nav)) - 1])
    if g == 1 and w:
        np.testing.assert_allclose(
            nav, pd.read_csv("verify.csv", skiprows=12, nrows=37).iloc[:, 1].values
        )
print(out)
np.testing.assert_allclose(
    np.array(out[:4]), pd.read_csv("verify.csv", skiprows=51).iloc[:, 2:4].values
)
