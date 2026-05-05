import React, { useState, useEffect } from "react";
import { ethers } from "ethers";

import TokenABI from "./abis/GovernanceToken.json";
import GovernorABI from "./abis/MyGovernor.json";

const TOKEN_ADDRESS = "0xBfDC1515b34436f439cADB696dCD816B19E7f9f6"; 
const GOVERNOR_ADDRESS = "0xd501036A93aAec1f84760294f8751d8D98aD98cC";

function App() {
  const [account, setAccount] = useState(null);
  const [balance, setBalance] = useState("0");
  const [votingPower, setVotingPower] = useState("0");
  const [delegatee, setDelegatee] = useState("");
  const [proposalId, setProposalId] = useState("");
  const [proposalState, setProposalState] = useState("");

  const connectWallet = async () => {
    if (window.ethereum) {
      const provider = new ethers.BrowserProvider(window.ethereum);
      const accounts = await provider.send("eth_requestAccounts", []);
      setAccount(accounts[0]);
      await refreshData(accounts[0], provider);
    }
  };

  const refreshData = async (addr, provider) => {
    const token = new ethers.Contract(TOKEN_ADDRESS, TokenABI.abi, provider);
    
    const bal = await token.balanceOf(addr);
    const votes = await token.getVotes(addr);
    const del = await token.delegates(addr);

    setBalance(ethers.formatUnits(bal, 18));
    setVotingPower(ethers.formatUnits(votes, 18));
    setDelegatee(del);
  };

  const delegate = async (targetAddress) => {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const token = new ethers.Contract(TOKEN_ADDRESS, TokenABI.abi, signer);
    
    const tx = await token.delegate(targetAddress);
    await tx.wait();
    alert("Delegation successful!");
    refreshData(account, provider);
  };

  const castVote = async (id, support) => {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const governor = new ethers.Contract(GOVERNOR_ADDRESS, GovernorABI.abi, signer);

    const tx = await governor.castVote(id, support); // 0=Against, 1=For, 2=Abstain
    await tx.wait();
    alert("Vote cast successfully!");
  };

  const checkProposal = async (id) => {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const governor = new ethers.Contract(GOVERNOR_ADDRESS, GovernorABI.abi, provider);
    const state = await governor.state(id);
    const states = ["Pending", "Active", "Canceled", "Defeated", "Succeeded", "Queued", "Expired", "Executed"];
    setProposalState(states[state]);
  };

  return (
    <div style={{ padding: "40px", fontFamily: "sans-serif" }}>
      <h1>DAO Governance Interface</h1>
      {!account ? (
        <button onClick={connectWallet}>Connect MetaMask</button>
      ) : (
        <div>
          <section style={{ marginBottom: "20px", border: "1px solid #ccc", padding: "10px" }}>
            <h3>Wallet Info</h3>
            <p><strong>Address:</strong> {account}</p>
            <p><strong>Balance:</strong> {balance} GTK</p>
            <p><strong>Voting Power:</strong> {votingPower}</p>
            <p><strong>Delegated To:</strong> {delegatee}</p>
            <input type="text" id="delAddr" placeholder="Delegate address" />
            <button onClick={() => delegate(document.getElementById("delAddr").value)}>Delegate</button>
          </section>

          <section style={{ border: "1px solid #ccc", padding: "10px" }}>
            <h3>Proposals</h3>
            <input 
              type="text" 
              placeholder="Proposal ID" 
              onChange={(e) => setProposalId(e.target.value)} 
            />
            <button onClick={() => checkProposal(proposalId)}>Check State</button>
            {proposalState && <p><strong>Status:</strong> {proposalState}</p>}
            
            <div style={{ marginTop: "10px" }}>
              <button onClick={() => castVote(proposalId, 1)} style={{ backgroundColor: "green", color: "white" }}>Vote For</button>
              <button onClick={() => castVote(proposalId, 0)} style={{ backgroundColor: "red", color: "white" }}>Vote Against</button>
              <button onClick={() => castVote(proposalId, 2)}>Abstain</button>
            </div>
          </section>
        </div>
      )}
    </div>
  );
}

export default App;