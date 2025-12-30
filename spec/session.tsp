import "@typespec/http";

using Http;

namespace Zitadel.SessionV2;

model Details {
  sequence: int64;

  @format("date-time")
  changeDate: string;

  resourceOwner: string;
}

@doc("Base64-encoded bytes per value.")
model Metadata is Record<string>;

model RequestChallenges {
  webAuthN?: RequestWebAuthNChallenge;
  otpSms?: RequestOtpSmsChallenge;
  otpEmail?: RequestOtpEmailChallenge;
}

model RequestWebAuthNChallenge {
  domain: string;
  userVerificationRequirement: UserVerificationRequirement;
}

model RequestOtpSmsChallenge {
  returnCode: boolean;
}

model OtpEmailSendCode {
  urlTemplate?: string;
}

model OtpEmailReturnCode {}

// NOTE: union/anyOf is not implemented by ogen, so use optional fields.
model RequestOtpEmailChallenge {
  sendCode?: OtpEmailSendCode;
  returnCode?: OtpEmailReturnCode;
}

model Challenges {
  webAuthN?: WebAuthNChallenge;
  otpSms?: string;
  otpEmail?: string;
}

model WebAuthNChallenge {
  publicKeyCredentialRequestOptions?: Record<unknown>;
}

enum UserVerificationRequirement {
  USER_VERIFICATION_REQUIREMENT_UNSPECIFIED,
  USER_VERIFICATION_REQUIREMENT_REQUIRED,
  USER_VERIFICATION_REQUIREMENT_PREFERRED,
  USER_VERIFICATION_REQUIREMENT_DISCOURAGED,
}

model Checks {
  user?: CheckUser;
  password?: CheckPassword;
  webAuthN?: CheckWebAuthN;
  idpIntent?: CheckIdpIntent;
  totp?: CheckTotp;
  otpSms?: CheckOtp;
  otpEmail?: CheckOtp;
  recoveryCode?: CheckRecoveryCode;
}

// NOTE: union/anyOf is not implemented by ogen, so use optional fields.
model CheckUser {
  userId?: string;
  loginName?: string;
}

model CheckPassword {
  password: string;
}

model CheckWebAuthN {
  credentialAssertionData?: Record<unknown>;
}

model CheckIdpIntent {
  idpIntentId: string;
  idpIntentToken: string;
}

model CheckTotp {
  code: string;
}

model CheckOtp {
  code: string;
}

model CheckRecoveryCode {
  code: string;
}

model UserAgentHeaderValues {
  values: string[];
}

model UserAgent {
  fingerprintId?: string;
  ip?: string;
  description?: string;
  header?: Record<UserAgentHeaderValues>;
}

model CreateSessionRequest {
  checks?: Checks;
  metadata?: Metadata;
  challenges?: RequestChallenges;
  userAgent?: UserAgent;

  @format("duration")
  lifetime?: string;
}

model CreateSessionResponse {
  details?: Details;
  sessionId: string;
  sessionToken: string;
  challenges?: Challenges;
}

model SetSessionRequest {
  sessionToken: string;
  checks?: Checks;
  metadata?: Metadata;
  challenges?: RequestChallenges;
  @format("duration")
  lifetime?: string;
}

model SetSessionResponse {
  details?: Details;
  sessionToken: string;
  challenges?: Challenges;
}

@route("/v2/sessions")
@tag("Sessions")
interface Sessions {
  @post create(@body body: CreateSessionRequest): CreateSessionResponse;
  @route("{sessionId}")
  @patch(#{ implicitOptionality: true })
  set(@path sessionId: string, @body body: SetSessionRequest): SetSessionResponse;
}
