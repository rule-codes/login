#if Passkey
    internal import Byte_Test_Support
    internal import Login
    internal import Login_Passkey

    extension Login.Passkey.Store.Laws {
        enum Example {}
    }

    extension Login.Passkey.Store.Laws.Example {
        static func bytes(_ hex: String) -> [UInt8] {
            var bytes: [UInt8] = []
            var high: UInt8?
            for digit in hex.utf8 {
                let value = (digit & 0x0f) &+ (digit >> 6) &* 9
                if let first = high {
                    bytes.append(first << 4 | value)
                    high = nil
                } else {
                    high = value
                }
            }
            return bytes
        }

        static var registrationChallenge: String {
            "AMMPt4UxxGTStncdq417YDwBFi8vpIa-pw8oOuVW4TA"
        }

        static var credential: [UInt8] {
            bytes(
                "f91f391db4c9b2fde0ea70189cba3fb63f579ba6122b33ad94ff3ec330084be4"
            )
        }

        static var registrationClient: [UInt8] {
            bytes(
                "7b2274797065223a22776562617574686e2e637265617465222c226368616c6c656e6765223a22414d4d507434557878475453746e63647134313759"
                    + "447742466938767049612d7077386f4f755657345441222c226f726967696e223a2268747470733a2f2f6578616d706c652e6f7267222c2263726f73"
                    + "734f726967696e223a66616c73652c22657874726144617461223a22636c69656e74446174614a534f4e206d617920626520657874656e6465642077"
                    + "697468206164646974696f6e616c206669656c647320696e20746865206675747572652c207375636820617320746869733a20426b5165446a646354"
                    + "427258426941774a544c453551227d"
            )
        }

        static var attestationObject: [UInt8] {
            bytes(
                "a363666d74646e6f6e656761747453746d74a068617574684461746158a4bfabc37432958b063360d3ad6461c9c4735ae7f8edd46592a5e0f01452b2"
                    + "e4b559000000008446ccb9ab1db374750b2367ff6f3a1f0020f91f391db4c9b2fde0ea70189cba3fb63f579ba6122b33ad94ff3ec330084be4a50102"
                    + "03262001215820afefa16f97ca9b2d23eb86ccb64098d20db90856062eb249c33a9b672f26df61225820930a56b87a2fca66334b03458abf879717c1"
                    + "2cc68ed73290af2e2664796b9220"
            )
        }

        static var authenticationChallenge: String {
            "OcDnUhQXulTUPo3JUXT0I97pvzzYBP9tZchXyav01Ag"
        }

        static var authenticationClient: [UInt8] {
            bytes(
                "7b2274797065223a22776562617574686e2e676574222c226368616c6c656e6765223a224f63446e55685158756c5455506f334a5558543049393770"
                    + "767a7a59425039745a63685879617630314167222c226f726967696e223a2268747470733a2f2f6578616d706c652e6f7267222c2263726f73734f72"
                    + "6967696e223a66616c73657d"
            )
        }

        static var authenticatorData: [UInt8] {
            bytes(
                "bfabc37432958b063360d3ad6461c9c4735ae7f8edd46592a5e0f01452b2e4b51900000000"
            )
        }

        static var signature: [Byte] {
            [Byte](
                bitPatterns: bytes(
                    "3046022100f50a4e2e4409249c4a853ba361282f09841df4dd4547a13a87780218deffcd380221008480ac0f0b93538174f575bf11a1dd5d78c6e486"
                        + "013f937295ea13653e331e87"
                )
            )
        }
    }
#endif
