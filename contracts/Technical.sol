// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Technical Project Contract
 * @dev A simple project management contract that allows
 *      project creation, funding, and completion tracking.
 */
contract Project {
    // Structure to store project details
    struct ProjectInfo {
        string name;
        string description;
        address payable owner;
        uint256 goal;
        uint256 fundsRaised;
        bool completed;
    }

    // Mapping project ID to project details
    mapping(uint256 => ProjectInfo) public projects;
    uint256 public projectCount;

    // Events
    event ProjectCreated(uint256 projectId, string name, uint256 goal, address owner);
    event ProjectFunded(uint256 projectId, uint256 amount, address funder);
    event ProjectCompleted(uint256 projectId);

    /**
     * @dev Create a new project.
     * @param _name Name of the project.
     * @param _description Short project description.
     * @param _goal Funding goal for the project.
     */
    function createProject(string memory _name, string memory _description, uint256 _goal) external {
        require(_goal > 0, "Goal must be greater than zero");

        projectCount++;
        projects[projectCount] = ProjectInfo({
            name: _name,
            description: _description,
            owner: payable(msg.sender),
            goal: _goal,
            fundsRaised: 0,
            completed: false
        });

        emit ProjectCreated(projectCount, _name, _goal, msg.sender);
    }

    /**
     * @dev Fund an existing project.
     * @param _projectId ID of the project to fund.
     */
    function fundProject(uint256 _projectId) external payable {
        ProjectInfo storage project = projects[_projectId];
        require(msg.value > 0, "Must send some ETH");
        require(!project.completed, "Project already completed");

        project.fundsRaised += msg.value;
        project.owner.transfer(msg.value);

        emit ProjectFunded(_projectId, msg.value, msg.sender);
    }

    /**
     * @dev Mark a project as completed (only by the project owner).
     * @param _projectId ID of the project to mark as complete.
     */
    function markAsCompleted(uint256 _projectId) external {
        ProjectInfo storage project = projects[_projectId];
        require(msg.sender == project.owner, "Only owner can mark complete");
        require(!project.completed, "Already completed");

        project.completed = true;
        emit ProjectCompleted(_projectId);
    }
}
