import Foundation
import JavaScriptCore

enum ZiweiEngineError: LocalizedError {
    case engineUnavailable(String)
    case scriptError(String)

    var errorDescription: String? {
        switch self {
        case .engineUnavailable(let m): return "Engine unavailable: \(m)"
        case .scriptError(let m): return m
        }
    }
}

/// JavaScriptCore 桥：加载 Resources/ziwei-engine.js（esbuild 打包的排盘引擎），
/// 所有调用经串行队列，线程安全。JSON 字符串进出，Swift 侧零拷贝解码为 Codable。
final class ZiweiEngine {

    static let shared = ZiweiEngine()

    private let context: JSContext
    private let queue = DispatchQueue(label: "cn.shineyin.PurpleStar.ziwei-engine")
    private var loadError: String?

    private init() {
        context = JSContext()!
        context.exceptionHandler = { [weak self] _, exception in
            self?.loadError = exception?.toString() ?? "unknown JS exception"
        }
        guard let url = Bundle.main.url(forResource: "ziwei-engine", withExtension: "js"),
              let source = try? String(contentsOf: url, encoding: .utf8) else {
            loadError = "ziwei-engine.js missing from app bundle"
            return
        }
        context.evaluateScript(source)
        if context.objectForKeyedSubscript("ZiweiNative") == nil
            || context.objectForKeyedSubscript("ZiweiNative").isUndefined {
            loadError = loadError ?? "ZiweiNative global not defined after loading engine"
        }
    }

    /// 排盘：BirthInput → (ZiweiChart, meta)
    func generate(_ input: BirthInput) throws -> ChartResult {
        try queue.sync {
            if let loadError { throw ZiweiEngineError.engineUnavailable(loadError) }

            let inputData: Data
            do { inputData = try JSONEncoder().encode(input) }
            catch { throw ZiweiEngineError.scriptError("encode input failed: \(error)") }
            guard let json = String(data: inputData, encoding: .utf8) else {
                throw ZiweiEngineError.scriptError("input is not UTF-8")
            }

            guard let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript("generateChartFromInput"),
                  let resultValue = fn.call(withArguments: [json]),
                  let resultString = resultValue.toString(),
                  let resultData = resultString.data(using: .utf8) else {
                throw ZiweiEngineError.scriptError("engine call returned nothing")
            }

            struct RawResult: Decodable {
                let ok: Bool
                let error: String?
                let chart: ZiweiChart?
                let meta: ChartMeta?
            }

            let raw: RawResult
            do { raw = try JSONDecoder().decode(RawResult.self, from: resultData) }
            catch { throw ZiweiEngineError.scriptError("decode result failed: \(error)") }

            guard raw.ok, let chart = raw.chart, let meta = raw.meta else {
                throw ZiweiEngineError.scriptError(raw.error ?? "chart generation failed")
            }
            return ChartResult(chart: chart, meta: meta)
        }
    }

    /// 农历 → 公历（农历生日输入用）
    func lunarToSolar(year: Int, month: Int, day: Int, isLeapMonth: Bool) -> (year: Int, month: Int, day: Int)? {
        queue.sync {
            guard let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript("lunarToSolar"),
                  let v = fn.call(withArguments: [year, month, day, isLeapMonth]),
                  !v.isUndefined, !v.isNull else { return nil }
            let obj = v.toObject() as? [String: Any]
            guard let y = obj?["year"] as? Int, let m = obj?["month"] as? Int, let d = obj?["day"] as? Int else { return nil }
            return (y, m, d)
        }
    }

    /// Star Twin：名人同盘匹配（基于已排定的 birthInfo，直接进引擎）
    func matchFamousTwin(birth: BirthInfo) throws -> TwinResult {
        try callBirthAPI("matchFamousTwinFromBirth", birth: birth) { data in
            try JSONDecoder().decode(TwinResult.self, from: data)
        }
    }

    /// 格局检测 + 命宫摘要
    func detectPatterns(birth: BirthInfo) throws -> PatternsResult {
        try callBirthAPI("patternsFromBirth", birth: birth) { data in
            try JSONDecoder().decode(PatternsResult.self, from: data)
        }
    }

    private func callBirthAPI<T>(_ fnName: String, birth: BirthInfo, decode: (Data) throws -> T) throws -> T {
        try queue.sync {
            if let loadError { throw ZiweiEngineError.engineUnavailable(loadError) }
            let payload: [String: Any] = [
                "year": birth.year, "month": birth.month, "day": birth.day,
                "hour": birth.hour, "gender": birth.gender,
            ]
            let jsonData = try JSONSerialization.data(withJSONObject: payload)
            let json = String(data: jsonData, encoding: .utf8)!

            guard let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript(fnName),
                  let resultValue = fn.call(withArguments: [json]),
                  let resultString = resultValue.toString(),
                  let resultData = resultString.data(using: .utf8) else {
                throw ZiweiEngineError.scriptError("engine call \(fnName) returned nothing")
            }
            return try decode(resultData)
        }
    }

    func compareCharts(a: BirthInfo, b: BirthInfo) throws -> CompareResult {
        try queue.sync {
            if let loadError { throw ZiweiEngineError.engineUnavailable(loadError) }
            let payload: [String: Any] = [
                "a": birthDict(a), "b": birthDict(b),
            ]
            let data = try JSONSerialization.data(withJSONObject: payload)
            let json = String(data: data, encoding: .utf8)!
            guard let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript("compareCharts"),
                  let v = fn.call(withArguments: [json]),
                  let s = v.toString(), let sd = s.data(using: .utf8) else {
                throw ZiweiEngineError.scriptError("compareCharts returned nothing")
            }
            return try JSONDecoder().decode(CompareResult.self, from: sd)
        }
    }

    /// 好友悬念卡（替朋友排盘，一句悬念）
    func friendTease(birth: BirthInfo) throws -> FriendTeaseResult {
        try callBirthAPI("friendTease", birth: birth) { data in
            try JSONDecoder().decode(FriendTeaseResult.self, from: data)
        }
    }

    private func birthDict(_ b: BirthInfo) -> [String: Any] {
        ["year": b.year, "month": b.month, "day": b.day, "hour": b.hour, "gender": b.gender]
    }

    /// 今日黄历（农历 + 干支 + 宜忌）
    func almanac(year: Int, month: Int, day: Int) -> AlmanacInfo? {
        queue.sync {
            let payload: [String: Any] = ["year": year, "month": month, "day": day]
            guard let data = try? JSONSerialization.data(withJSONObject: payload),
                  let json = String(data: data, encoding: .utf8),
                  let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript("almanac"),
                  let v = fn.call(withArguments: [json]),
                  let s = v.toString(), let sd = s.data(using: .utf8),
                  let info = try? JSONDecoder().decode(AlmanacInfo.self, from: sd),
                  info.ok else { return nil }
            return info
        }
    }

    /// 吉时：12 时辰黄黑道值神 + 宜忌
    func hourFortune(year: Int, month: Int, day: Int) -> HourFortune? {
        queue.sync {
            let payload: [String: Any] = ["year": year, "month": month, "day": day]
            guard let data = try? JSONSerialization.data(withJSONObject: payload),
                  let json = String(data: data, encoding: .utf8),
                  let native = context.objectForKeyedSubscript("ZiweiNative"),
                  let fn = native.objectForKeyedSubscript("hourFortune"),
                  let v = fn.call(withArguments: [json]),
                  let s = v.toString(), let sd = s.data(using: .utf8),
                  let info = try? JSONDecoder().decode(HourFortune.self, from: sd),
                  info.ok else { return nil }
            return info
        }
    }

    var engineVersion: String {
        queue.sync {
            context.objectForKeyedSubscript("ZiweiNative")?
                .objectForKeyedSubscript("version")?.toString() ?? "unknown"
        }
    }
}
