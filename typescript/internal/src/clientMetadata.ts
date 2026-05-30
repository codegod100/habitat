import { normalizeOrigin } from "./origin";
import type { OAuthClientMetadata } from "@atproto/oauth-client-browser";

export default (clientName: string, domain: string) => {
  const origin = normalizeOrigin(domain) as OAuthClientMetadata["client_uri"];
  return ({
    client_id: `${origin}/client-metadata.json`,
    client_name: clientName,
    client_uri: origin,
    redirect_uris: [
      `${origin}/oauth-login`,
      origin,
    ] as OAuthClientMetadata["redirect_uris"],
    scope: "atproto transition:generic",
    grant_types: ["authorization_code", "refresh_token"],
    response_types: ["code"],
    token_endpoint_auth_method: "none",
    application_type: "web",
    dpop_bound_access_tokens: true,
    logo_uri: `${origin}/habitat.png` as OAuthClientMetadata["logo_uri"],
  }) satisfies Omit<
    OAuthClientMetadata,
    "subject_type" | "authorization_signed_response_alg"
  >;
};
