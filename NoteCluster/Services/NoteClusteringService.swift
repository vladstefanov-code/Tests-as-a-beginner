import Foundation
import NaturalLanguage

struct ClusterResult {
    let projectName: String
    let keywords: [String]
    let noteIDs: [UUID]
}

actor NoteClusteringService {

    func extractKeywords(from text: String) -> [String] {
        let tagger = NLTagger(tagSchemes: [.lemma, .nameType, .lexicalClass])
        tagger.string = text

        var keywords: [String: Int] = [:]
        let options: NLTagger.Options = [.omitPunctuation, .omitWhitespace, .omitOther]

        tagger.enumerateTags(
            in: text.startIndex..<text.endIndex,
            unit: .word,
            scheme: .lexicalClass,
            options: options
        ) { tag, tokenRange in
            if let tag = tag {
                let word = String(text[tokenRange]).lowercased()
                let isRelevant = tag == .noun || tag == .verb || tag == .adjective
                let isLongEnough = word.count > 2

                if isRelevant && isLongEnough {
                    keywords[word, default: 0] += 1
                }
            }
            return true
        }

        return keywords
            .sorted { $0.value > $1.value }
            .prefix(10)
            .map(\.key)
    }

    func clusterNotes(_ notes: [(id: UUID, text: String, keywords: [String])]) -> [ClusterResult] {
        guard !notes.isEmpty else { return [] }

        let embedding = NLEmbedding.wordEmbedding(for: .english)
        var similarityMatrix: [[Double]] = Array(
            repeating: Array(repeating: 0.0, count: notes.count),
            count: notes.count
        )

        for i in 0..<notes.count {
            for j in (i + 1)..<notes.count {
                let similarity = computeSimilarity(
                    keywords1: notes[i].keywords,
                    keywords2: notes[j].keywords,
                    text1: notes[i].text,
                    text2: notes[j].text,
                    embedding: embedding
                )
                similarityMatrix[i][j] = similarity
                similarityMatrix[j][i] = similarity
            }
        }

        let clusters = agglomerativeClustering(
            similarityMatrix: similarityMatrix,
            threshold: 0.3
        )

        return clusters.map { clusterIndices in
            let clusterNotes = clusterIndices.map { notes[$0] }
            let allKeywords = clusterNotes.flatMap(\.keywords)

            var keywordCounts: [String: Int] = [:]
            for kw in allKeywords {
                keywordCounts[kw, default: 0] += 1
            }

            let topKeywords = keywordCounts
                .sorted { $0.value > $1.value }
                .prefix(5)
                .map(\.key)

            let projectName = generateProjectName(from: topKeywords)

            return ClusterResult(
                projectName: projectName,
                keywords: topKeywords,
                noteIDs: clusterNotes.map(\.id)
            )
        }
    }

    private func computeSimilarity(
        keywords1: [String],
        keywords2: [String],
        text1: String,
        text2: String,
        embedding: NLEmbedding?
    ) -> Double {
        // Jaccard similarity on keywords
        let set1 = Set(keywords1)
        let set2 = Set(keywords2)
        let intersection = set1.intersection(set2).count
        let union = set1.union(set2).count
        let jaccardSimilarity = union > 0 ? Double(intersection) / Double(union) : 0.0

        // Embedding-based similarity if available
        var embeddingSimilarity = 0.0
        if let embedding = embedding {
            var totalSim = 0.0
            var count = 0
            for w1 in keywords1 {
                for w2 in keywords2 {
                    if let dist = embedding.distance(between: w1, and: w2) {
                        totalSim += max(0, 1.0 - dist)
                        count += 1
                    }
                }
            }
            embeddingSimilarity = count > 0 ? totalSim / Double(count) : 0.0
        }

        return 0.4 * jaccardSimilarity + 0.6 * embeddingSimilarity
    }

    private func agglomerativeClustering(
        similarityMatrix: [[Double]],
        threshold: Double
    ) -> [[Int]] {
        let n = similarityMatrix.count
        var clusters: [[Int]] = (0..<n).map { [$0] }

        while clusters.count > 1 {
            var maxSim = -1.0
            var mergeI = 0
            var mergeJ = 0

            for i in 0..<clusters.count {
                for j in (i + 1)..<clusters.count {
                    let sim = averageLinkage(
                        cluster1: clusters[i],
                        cluster2: clusters[j],
                        similarityMatrix: similarityMatrix
                    )
                    if sim > maxSim {
                        maxSim = sim
                        mergeI = i
                        mergeJ = j
                    }
                }
            }

            guard maxSim >= threshold else { break }

            clusters[mergeI].append(contentsOf: clusters[mergeJ])
            clusters.remove(at: mergeJ)
        }

        return clusters
    }

    private func averageLinkage(
        cluster1: [Int],
        cluster2: [Int],
        similarityMatrix: [[Double]]
    ) -> Double {
        var total = 0.0
        var count = 0
        for i in cluster1 {
            for j in cluster2 {
                total += similarityMatrix[i][j]
                count += 1
            }
        }
        return count > 0 ? total / Double(count) : 0.0
    }

    private func generateProjectName(from keywords: [String]) -> String {
        guard !keywords.isEmpty else { return "Unnamed Project" }

        let topWords = keywords.prefix(3).map { word in
            word.prefix(1).uppercased() + word.dropFirst()
        }

        return topWords.joined(separator: " & ")
    }
}
