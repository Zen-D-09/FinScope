import json
from fetch import codes
import pandas as pd

D = pd.date_range("2019-01-01", periods=95, freq="ME")
stocks = []
records = []
for i, c in enumerate(codes):
    f, p = [json.load(open("data/" + c + str(j) + ".json"))["data"] for j in range(2)]
    a = p[("sh" if c.startswith("6") else "sz") + c]["hfqmonth"]
    assert [r[0][:7] for r in a] == list(D.strftime("%Y-%m"))
    assert all(r["SECURITY_CODE"] == c for r in f)
    stocks.append((f, a))
for k in range(21, 95):
    for i, (f, a) in enumerate(stocks):
        signal = a[k][0]
        r = next(
            x
            for x in sorted(f, key=lambda z: z["REPORT_DATE"], reverse=True)
            if x["NOTICE_DATE"][:10] < signal
        )
        assert r["REPORT_DATE"] < r["NOTICE_DATE"]
        cash = r["JYXJLYYSR"] * 100
        records.append(
            dict(
                t=k - 22,
                i=i,
                name=r["SECURITY_NAME_ABBR"],
                code=codes[i],
                signal=signal,
                year=r["REPORT_DATE"][:4],
                notice=r["NOTICE_DATE"][:10],
                roe=r["ROEJQ"],
                debt=r["ZCFZL"],
                cash=cash,
                mom=100 * (float(a[k - 1][2]) / float(a[k - 7][2]) - 1),
                close=float(a[k][2]),
                r=float(a[k + 1][2]) / float(a[k][2]) - 1 if k < 94 else None,
            )
        )
df = pd.DataFrame(records)
assert df.iloc[:-24].notnull().all().all()
df.to_csv("panel.csv", index=False, encoding="utf-8-sig")
m = []
for t, g in df.groupby("t"):
    X = (g[["roe", "debt", "mom", "cash"]].rank() - 1) / 23 * 2 - 1
    X.debt *= -1
    m.append([dict(d, x=x) for d, x in zip(g.to_dict("records"), X.values.tolist())])
for d in m[-1]:
    d["r"] = None
json.dump(m, open("panel.json", "w"), ensure_ascii=False, allow_nan=False)
print(df.groupby("year").size(), df.signal.min(), df.signal.max())
