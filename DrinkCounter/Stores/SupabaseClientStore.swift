import Foundation
import Supabase

final class SupabaseClientStore {

    static let shared = SupabaseClientStore()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://nsdcbqmkjhjsfjvdiznh.supabase.co")!,
            supabaseKey: "sb_publishable_hcMRhI-C5o-SVmNUS8WPqw_tFHwfdQP"
        )
    }
}
